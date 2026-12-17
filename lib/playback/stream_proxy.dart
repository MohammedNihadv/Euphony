import 'dart:async';
import 'dart:io';
import 'dart:math';

import '../core/log.dart';

final _log = logFor('stream_proxy');

/// A loopback HTTP proxy that makes googlevideo audio streams playable.
///
/// googlevideo answers a range request reliably only when it is **small and
/// bounded**: probes return 206 for ranges up to 512 KB while open-ended
/// requests (`bytes=0-`), unranged GETs, or single ranges of 1 MB+ frequently
/// fail with 403. Meanwhile ExoPlayer and libmpv issue either unranged GETs or
/// open-ended `Range: bytes=0-` requests — and treat a short 512 KB `206`
/// response as end-of-stream, skipping to the next track mid-song.
///
/// This proxy bridges both sides cleanly:
///  * To the player (`ExoPlayer` / `libmpv` / `AVPlayer`), it serves a single
///    continuous `200 OK` (or full requested `206 Partial Content`) response
///    with exact total `Content-Length` and `Accept-Ranges: bytes` seeking.
///  * Upstream to `googlevideo`, it fetches sequential [_chunkSize] (512 KB)
///    bounded chunks with UA fallback and transient-error retries, aborting
///    the socket rather than emitting a clean EOF if an unrecoverable mid-stream
///    403 occurs so the player triggers recovery instead of skipping tracks.
class StreamProxy {
  StreamProxy._(this._server, this.port);

  final HttpServer _server;
  final int port;

  /// Largest upstream range googlevideo reliably serves across client profiles.
  static const int _chunkSize = 512 * 1024;

  static const String _defaultUserAgent =
      'com.google.android.youtube/19.09.37 (Linux; U; Android 11) gzip';

  final Map<String, ({String url, String? userAgent})> _urls = {};
  var _counter = 0;

  final HttpClient _client = HttpClient()
    // Fail fast on hung sockets so retries happen without stalling playback.
    ..connectionTimeout = const Duration(seconds: 10)
    ..autoUncompress = false
    ..idleTimeout = const Duration(seconds: 30);

  static StreamProxy? _instance;

  /// Starts (or reuses) the shared proxy bound to loopback.
  ///
  /// If the server has crashed (e.g. after OS background socket reclaim),
  /// the stale instance is discarded and a fresh one is created.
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
          await _abortOrClose(request.response);
        }
      },
      onError: (Object error) {
        _log.warning('stream proxy server error, resetting: $error');
        _instance = null;
        try {
          _server.close(force: true);
        } catch (_) {}
      },
    );
  }

  Future<({HttpClientResponse response, String usedUa})?> _fetchChunkWithRetry(
    Uri uri,
    int start,
    int end,
    String preferredUa, {
    required String methodLabel,
  }) async {
    Future<HttpClientResponse?> attemptOnce(String ua) async {
      for (var retry = 0; retry < 3; retry++) {
        try {
          final upstream = await _client.getUrl(uri);
          upstream.headers.set(HttpHeaders.rangeHeader, 'bytes=$start-$end');
          upstream.headers.set(HttpHeaders.userAgentHeader, ua);
          final res = await upstream.close();
          if (res.statusCode >= 500 && retry < 2) {
            await res.drain<void>();
            await Future<void>.delayed(
              Duration(milliseconds: 150 * (retry + 1)),
            );
            continue;
          }
          return res;
        } catch (e) {
          if (retry == 2) {
            _log.warning(
              'upstream chunk error on $methodLabel bytes=$start-$end: $e',
            );
            return null;
          }
          await Future<void>.delayed(Duration(milliseconds: 150 * (retry + 1)));
        }
      }
      return null;
    }

    var usedUa = preferredUa;
    var response = await attemptOnce(usedUa);
    if (response == null) return null;

    if (response.statusCode == HttpStatus.forbidden &&
        usedUa != _defaultUserAgent) {
      _log.warning(
        'upstream HTTP 403 with client UA on $methodLabel '
        'bytes=$start-$end (c=${uri.queryParameters['c'] ?? 'unknown'}), '
        'retrying with default UA',
      );
      await response.drain<void>();
      usedUa = _defaultUserAgent;
      response = await attemptOnce(usedUa);
      if (response == null) return null;
    }

    return (response: response, usedUa: usedUa);
  }

  static int? _parseTotalFromContentRange(String? cr) {
    if (cr == null) return null;
    final match = RegExp(r'/(\d+)').firstMatch(cr);
    return match == null ? null : int.tryParse(match.group(1)!);
  }

  Future<void> _abortOrClose(HttpResponse response) async {
    try {
      final socket = await response.detachSocket(writeHeaders: false);
      socket.destroy();
    } catch (_) {
      try {
        await response.close();
      } catch (_) {}
    }
  }

  Future<void> _relay(
    HttpRequest request,
    String remoteUrl, {
    String? userAgent,
  }) async {
    final uri = Uri.parse(remoteUrl);
    final queryTotal = int.tryParse(uri.queryParameters['clen'] ?? '');

    var start = 0;
    int? requestedEnd;
    final incomingRange = request.headers.value(HttpHeaders.rangeHeader);
    final hasRangeHeader = incomingRange != null;
    if (incomingRange != null) {
      final m = RegExp(r'bytes=(\d+)-(\d*)').firstMatch(incomingRange);
      if (m != null) {
        start = int.tryParse(m.group(1)!) ?? 0;
        final e = m.group(2);
        if (e != null && e.isNotEmpty) requestedEnd = int.tryParse(e);
      }
    }

    if ((queryTotal != null && queryTotal > 0 && start >= queryTotal) ||
        (requestedEnd != null && requestedEnd < start)) {
      request.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
      if (queryTotal != null && queryTotal > 0) {
        request.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes */$queryTotal',
        );
      }
      await request.response.close();
      return;
    }

    final isHead = request.method.toUpperCase() == 'HEAD';
    var activeUa = (userAgent != null && userAgent.isNotEmpty)
        ? userAgent
        : _defaultUserAgent;

    if (isHead) {
      final headFetch = await _fetchChunkWithRetry(
        uri,
        0,
        0,
        activeUa,
        methodLabel: 'HEAD',
      );
      if (headFetch == null) {
        request.response.statusCode = HttpStatus.badGateway;
        await request.response.close();
        return;
      }
      final res = headFetch.response;
      await res.drain<void>();
      if (res.statusCode >= 400) {
        _log.warning(
          'upstream HTTP ${res.statusCode} on HEAD '
          '(c=${uri.queryParameters['c'] ?? 'unknown'})',
        );
      }
      request.response.statusCode = res.statusCode == HttpStatus.partialContent
          ? HttpStatus.ok
          : res.statusCode;
      final ct = res.headers.value(HttpHeaders.contentTypeHeader);
      if (ct != null) {
        request.response.headers.set(HttpHeaders.contentTypeHeader, ct);
      }
      final parsedTotal =
          queryTotal ??
          _parseTotalFromContentRange(
            res.headers.value(HttpHeaders.contentRangeHeader),
          );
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

    // Fetch the initial bounded chunk before writing response headers so we
    // learn the content type/total size and surface any initial HTTP 403 cleanly.
    var firstChunkEnd = start + _chunkSize - 1;
    if (requestedEnd != null && requestedEnd < firstChunkEnd) {
      firstChunkEnd = requestedEnd;
    }
    if (queryTotal != null &&
        queryTotal > 0 &&
        firstChunkEnd > queryTotal - 1) {
      firstChunkEnd = queryTotal - 1;
    }

    final firstFetch = await _fetchChunkWithRetry(
      uri,
      start,
      firstChunkEnd,
      activeUa,
      methodLabel: request.method,
    );
    if (firstFetch == null) {
      request.response.statusCode = HttpStatus.badGateway;
      await request.response.close();
      return;
    }

    activeUa = firstFetch.usedUa;
    var currentResponse = firstFetch.response;

    if (currentResponse.statusCode >= 400) {
      _log.warning(
        'upstream HTTP ${currentResponse.statusCode} on ${request.method} '
        'bytes=$start-$firstChunkEnd (c=${uri.queryParameters['c'] ?? 'unknown'})',
      );
      request.response.statusCode = currentResponse.statusCode;
      await currentResponse.pipe(request.response);
      return;
    }

    final parsedTotal =
        queryTotal ??
        _parseTotalFromContentRange(
          currentResponse.headers.value(HttpHeaders.contentRangeHeader),
        );
    final int? finalEnd = requestedEnd != null
        ? (parsedTotal != null && parsedTotal > 0
              ? min(requestedEnd, parsedTotal - 1)
              : requestedEnd)
        : (parsedTotal != null && parsedTotal > 0 ? parsedTotal - 1 : null);

    // Emit a single continuous 200 (or full requested 206) response covering
    // start..finalEnd so ExoPlayer/libmpv never sees a 512 KB chunk EOF mid-song.
    request.response.bufferOutput = false;
    request.response.statusCode = hasRangeHeader
        ? HttpStatus.partialContent
        : HttpStatus.ok;
    final ct = currentResponse.headers.value(HttpHeaders.contentTypeHeader);
    if (ct != null) {
      request.response.headers.set(HttpHeaders.contentTypeHeader, ct);
    }
    if (hasRangeHeader) {
      if (finalEnd != null) {
        final rangeTotal = parsedTotal?.toString() ?? '*';
        request.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-$finalEnd/$rangeTotal',
        );
      } else {
        final cr = currentResponse.headers.value(
          HttpHeaders.contentRangeHeader,
        );
        if (cr != null) {
          request.response.headers.set(HttpHeaders.contentRangeHeader, cr);
        }
      }
    }
    if (finalEnd != null) {
      request.response.headers.set(
        HttpHeaders.contentLengthHeader,
        (finalEnd - start + 1).toString(),
      );
    }
    request.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');

    var offset = start;
    var chunkExpectedLen = firstChunkEnd - start + 1;
    var downstreamClosed = false;

    Future<bool> pumpResponse(HttpClientResponse res) async {
      var got = 0;
      try {
        await for (final data in res) {
          request.response.add(data);
          got += data.length;
        }
        await request.response.flush();
      } catch (_) {
        // Player cancelled / sought away / closed connection mid-stream.
        downstreamClosed = true;
        return false;
      }
      offset += got;
      return got > 0 && got >= chunkExpectedLen;
    }

    final shouldContinue = await pumpResponse(currentResponse);
    if (downstreamClosed) return;

    // Continue paging bounded <= 512 KB upstream chunks into the same response.
    if (shouldContinue || (finalEnd != null && offset <= finalEnd)) {
      while (!downstreamClosed && (finalEnd == null || offset <= finalEnd)) {
        var nextEnd = offset + _chunkSize - 1;
        if (finalEnd != null && nextEnd > finalEnd) {
          nextEnd = finalEnd;
        }
        chunkExpectedLen = nextEnd - offset + 1;
        if (chunkExpectedLen <= 0) break;

        final nextFetch = await _fetchChunkWithRetry(
          uri,
          offset,
          nextEnd,
          activeUa,
          methodLabel: request.method,
        );
        if (nextFetch == null) {
          // Abort downstream socket rather than clean EOF so player triggers
          // error recovery instead of mistaking a truncated track for complete.
          await _abortOrClose(request.response);
          return;
        }
        activeUa = nextFetch.usedUa;
        currentResponse = nextFetch.response;

        if (currentResponse.statusCode >= 400) {
          await currentResponse.drain<void>();
          if (currentResponse.statusCode ==
                  HttpStatus.requestedRangeNotSatisfiable &&
              finalEnd == null) {
            break;
          }
          _log.warning(
            'upstream HTTP ${currentResponse.statusCode} mid-stream at '
            'bytes=$offset-$nextEnd (c=${uri.queryParameters['c'] ?? 'unknown'})',
          );
          await _abortOrClose(request.response);
          return;
        }

        final more = await pumpResponse(currentResponse);
        if (downstreamClosed) return;
        if (!more && finalEnd == null) break;
      }
    }

    if (finalEnd != null && offset <= finalEnd) {
      _log.warning(
        'truncated stream at $offset/${finalEnd + 1} bytes, aborting response',
      );
      await _abortOrClose(request.response);
      return;
    }

    await request.response.close();
  }
}
