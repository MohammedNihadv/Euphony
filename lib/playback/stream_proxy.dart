import 'dart:async';
import 'dart:io';

import '../core/log.dart';

final _log = logFor('stream_proxy');

/// A loopback HTTP proxy that makes googlevideo audio streams playable.
///
/// googlevideo answers a range request only when it is **small and bounded**:
/// a probe on this device returned 206 for ranges up to 512 KB but 403 for an
/// open-ended range (`bytes=0-`), for no range at all, and for any single range
/// of 1 MB or more. ExoPlayer (the engine behind just_audio on Android) opens a
/// progressive stream with one large, open-ended request — exactly what
/// googlevideo refuses — so every track failed to load with "Source error /
/// 403" even though the URL itself was fine.
///
/// This proxy sits between ExoPlayer and googlevideo. ExoPlayer connects to
/// `http://127.0.0.1:<port>/<id>` and reads sequentially; for each read the
/// proxy fetches at most [_chunkSize] bytes from googlevideo with an explicit
/// bounded range, returns a proper `206` + `Content-Range`, and lets ExoPlayer
/// come back for the next chunk. A few-MB song becomes a dozen small requests,
/// all of which googlevideo accepts.
class StreamProxy {
  StreamProxy._(this._server, this.port);

  final HttpServer _server;
  final int port;

  /// Largest range googlevideo serves without a 403 on this class of URL.
  static const int _chunkSize = 512 * 1024;

  static const String _defaultUserAgent =
      'com.google.android.youtube/19.09.37 (Linux; U; Android 11) gzip';

  final Map<String, ({String url, String? userAgent})> _urls = {};
  var _counter = 0;

  final HttpClient _client = HttpClient()
    // Reduced from 20 s: on Samsung, a hung connection should fail fast so
    // we can retry rather than blocking playback for half a minute.
    ..connectionTimeout = const Duration(seconds: 10)
    ..autoUncompress = false
    ..idleTimeout = const Duration(seconds: 30);

  static StreamProxy? _instance;

  /// Starts (or reuses) the shared proxy bound to loopback.
  ///
  /// If the server has crashed (e.g. after Samsung's OS kills background
  /// sockets), the stale instance is discarded and a fresh one is created.
  static Future<StreamProxy> start() async {
    final existing = _instance;
    if (existing != null) return existing;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final proxy = StreamProxy._(server, server.port);
    proxy._listen();
    _instance = proxy;
    _log.info('stream proxy on 127.0.0.1:${server.port}');
    return proxy;
  }

  /// Registers [remoteUrl] and returns the local URL the player should open.
  String localUrlFor(String remoteUrl, {String? userAgent}) {
    final id = (_counter++).toString();
    _urls[id] = (url: remoteUrl, userAgent: userAgent);
    if (_urls.length > 100) {
      _urls.remove(_urls.keys.first);
    }
    return 'http://127.0.0.1:$port/$id';
  }

  void _listen() {
    _server.listen(
      (request) async {
        final id = request.uri.pathSegments.isNotEmpty
            ? request.uri.pathSegments.first
            : '';
        final target = _urls[id];
        if (target == null) {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
          return;
        }
        try {
          await _relay(request, target.url, userAgent: target.userAgent);
        } catch (e) {
          _log.warning('relay error: $e');
          try {
            request.response.statusCode = HttpStatus.badGateway;
            await request.response.close();
          } catch (_) {}
        }
      },
      onError: (Object error) {
        // The server socket died (e.g. Samsung killed the loopback interface
        // during aggressive battery optimisation). Reset the singleton so the
        // next call to start() creates a fresh server on a new port.
        _log.warning('stream proxy server error, resetting: $error');
        _instance = null;
        try {
          _server.close(force: true);
        } catch (_) {}
      },
    );
  }

  Future<void> _relay(
    HttpRequest request,
    String remoteUrl, {
    String? userAgent,
  }) async {
    final uri = Uri.parse(remoteUrl);
    final total = int.tryParse(uri.queryParameters['clen'] ?? '');

    // Where ExoPlayer wants to read from, and (optionally) an explicit end.
    var start = 0;
    int? requestedEnd;
    final incoming = request.headers.value(HttpHeaders.rangeHeader);
    if (incoming != null) {
      final m = RegExp(r'bytes=(\d+)-(\d*)').firstMatch(incoming);
      if (m != null) {
        start = int.tryParse(m.group(1)!) ?? 0;
        final e = m.group(2);
        if (e != null && e.isNotEmpty) requestedEnd = int.tryParse(e);
      }
    }

    // If requested start exceeds total content length, return 416 Range Not Satisfiable
    if (total != null && total > 0 && start >= total) {
      request.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
      request.response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes */$total',
      );
      await request.response.close();
      return;
    }

    final isHead = request.method.toUpperCase() == 'HEAD';

    // Cap the upstream fetch to a chunk googlevideo will actually serve.
    var end = isHead ? 0 : (start + _chunkSize - 1);
    if (!isHead && requestedEnd != null && requestedEnd < end) {
      end = requestedEnd;
    }
    if (total != null && total > 0 && end > total - 1) {
      end = total - 1;
    }

    final effectiveUa =
        (userAgent != null && userAgent.isNotEmpty)
            ? userAgent
            : _defaultUserAgent;

    Future<HttpClientResponse> fetchChunk(String ua) async {
      final upstream = await _client.getUrl(uri);
      upstream.headers.set(HttpHeaders.rangeHeader, 'bytes=$start-$end');
      upstream.headers.set(HttpHeaders.userAgentHeader, ua);
      return upstream.close();
    }

    var response = await fetchChunk(effectiveUa);
    if (response.statusCode == HttpStatus.forbidden &&
        effectiveUa != _defaultUserAgent) {
      _log.warning(
        'upstream HTTP 403 with client UA on ${request.method} '
        'bytes=$start-$end (c=${uri.queryParameters['c'] ?? 'unknown'}), '
        'retrying with default UA',
      );
      await response.drain<void>();
      response = await fetchChunk(_defaultUserAgent);
    }

    if (response.statusCode >= 400) {
      _log.warning(
        'upstream HTTP ${response.statusCode} on ${request.method} '
        'bytes=$start-$end (c=${uri.queryParameters['c'] ?? 'unknown'})',
      );
    }

    void copy(String name) {
      final v = response.headers.value(name);
      if (v != null) request.response.headers.set(name, v);
    }

    if (isHead) {
      await response.drain<void>();
      request.response.statusCode = response.statusCode == HttpStatus.partialContent
          ? HttpStatus.ok
          : response.statusCode;
      copy(HttpHeaders.contentTypeHeader);
      final cr = response.headers.value(HttpHeaders.contentRangeHeader);
      final parsedTotal = total ??
          (cr != null
              ? int.tryParse(RegExp(r'/(\d+)').firstMatch(cr)?.group(1) ?? '')
              : null);
      if (parsedTotal != null && parsedTotal > 0) {
        request.response.headers.set(
          HttpHeaders.contentLengthHeader,
          parsedTotal.toString(),
        );
      }
      request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
      await request.response.close();
      return;
    }

    // Relay status (206) and the byte-range headers ExoPlayer/libmpv need to page on.
    request.response.statusCode = response.statusCode;
    copy(HttpHeaders.contentTypeHeader);
    copy(HttpHeaders.contentRangeHeader);
    copy(HttpHeaders.contentLengthHeader);
    copy(HttpHeaders.acceptRangesHeader);
    request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');

    await response.pipe(request.response);
  }
}
