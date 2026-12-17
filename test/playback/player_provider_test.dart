import 'dart:io';
import 'dart:math';

import 'package:euphony/domain/artist_ref.dart';
import 'package:euphony/domain/song.dart';
import 'package:euphony/playback/player_provider.dart';
import 'package:euphony/playback/stream_proxy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Song _song(String id) =>
    Song(id: id, title: 'Track $id', artists: const <ArtistRef>[]);

/// A queue of [count] songs in natural order, sitting on [current].
QueueState _queue(int count, {int current = 0, List<int>? order}) => QueueState(
  queue: [for (var i = 0; i < count; i++) _song('$i')],
  currentIndex: current,
  order: order ?? List<int>.generate(count, (i) => i),
);

void main() {
  group('buildOrder', () {
    test('is the natural order when not shuffling', () {
      expect(buildOrder(length: 4, current: 2, shuffle: false), [0, 1, 2, 3]);
    });

    test('puts the playing track first so shuffling does not skip it', () {
      final order = buildOrder(
        length: 5,
        current: 3,
        shuffle: true,
        random: Random(1),
      );
      expect(order.first, 3);
      expect(order.toSet(), {0, 1, 2, 3, 4});
    });

    test('shuffles the whole list when nothing is playing yet', () {
      final order = buildOrder(
        length: 4,
        current: -1,
        shuffle: true,
        random: Random(1),
      );
      expect(order.toSet(), {0, 1, 2, 3});
    });

    test('handles an empty queue', () {
      expect(buildOrder(length: 0, current: -1, shuffle: true), isEmpty);
    });
  });

  group('QueueState.nextIndex', () {
    test('advances through the order', () {
      expect(_queue(3, current: 0).nextIndex(wrap: false), 1);
      expect(_queue(3, current: 1).nextIndex(wrap: false), 2);
    });

    test('stops at the end without wrap', () {
      expect(_queue(3, current: 2).nextIndex(wrap: false), isNull);
    });

    test('returns to the start with wrap, which is what repeat-all means', () {
      expect(_queue(3, current: 2).nextIndex(wrap: true), 0);
    });

    test('follows the shuffled order, not the queue order', () {
      final shuffled = _queue(4, current: 2, order: [2, 0, 3, 1]);
      expect(shuffled.nextIndex(wrap: false), 0);
      expect(
        _queue(4, current: 3, order: [2, 0, 3, 1]).nextIndex(wrap: false),
        1,
      );
    });

    test('is null for an empty queue rather than throwing', () {
      expect(const QueueState().nextIndex(wrap: true), isNull);
    });
  });

  group('QueueState.previousIndex', () {
    test('steps back through the order', () {
      expect(_queue(3, current: 2).previousIndex(wrap: false), 1);
    });

    test('stops at the start without wrap', () {
      expect(_queue(3, current: 0).previousIndex(wrap: false), isNull);
    });

    test('wraps to the last track with repeat on', () {
      expect(_queue(3, current: 0).previousIndex(wrap: true), 2);
    });
  });

  group('QueueState.ordered', () {
    test('lists the queue in playback order, paired with queue indices', () {
      final shuffled = _queue(3, order: [2, 0, 1]);
      expect(
        shuffled.ordered.map((e) => e.$1).toList(),
        [2, 0, 1],
        reason: 'the queue screen shows what plays next, not album order',
      );
      expect(shuffled.ordered.map((e) => e.$2.id).toList(), ['2', '0', '1']);
    });

    test('drops indices that no longer address a track', () {
      // A malformed order must not crash the queue screen.
      const state = QueueState(queue: [], currentIndex: -1, order: [0, 1]);
      expect(state.ordered, isEmpty);
    });
  });

  group('PlaybackNotifier', () {
    /// A container holding a real [queueProvider], disposed after each test.
    ({PlaybackNotifier notifier, QueueState Function() read}) harness(
      int count, {
      int startIndex = 0,
    }) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(queueProvider.notifier)
        ..playQueue([
          for (var i = 0; i < count; i++) _song('$i'),
        ], startIndex: startIndex);
      return (notifier: notifier, read: () => container.read(queueProvider));
    }

    group('reorder', () {
      test('moves a row down', () {
        final h = harness(4)..notifier.reorder(0, 2);
        expect(h.read().order, [1, 2, 0, 3]);
      });

      test('moves a row up', () {
        final h = harness(4)..notifier.reorder(3, 1);
        expect(h.read().order, [0, 3, 1, 2]);
      });

      test('is a no-op when the row does not move', () {
        final h = harness(3)..notifier.reorder(1, 1);
        expect(h.read().order, [0, 1, 2]);
      });

      test('ignores an out-of-range row instead of throwing', () {
        final h = harness(3)
          ..notifier.reorder(9, 0)
          ..notifier.reorder(-1, 0);
        expect(h.read().order, [0, 1, 2]);
      });

      test('does not change which track is playing', () {
        final h = harness(4, startIndex: 2)..notifier.reorder(0, 3);
        expect(h.read().currentIndex, 2);
        expect(h.read().currentSong?.id, '2');
      });

      test('changes what plays next', () {
        // Order starts [0,1,2,3] on track 0; move track 3 to sit right after.
        final h = harness(4)..notifier.reorder(3, 1);
        expect(h.read().nextIndex(wrap: false), 3);
      });
    });

    group('removeFromQueue', () {
      test('drops the track and reindexes the order', () {
        final h = harness(4)..notifier.removeFromQueue(1);
        expect(h.read().queue.map((s) => s.id).toList(), ['0', '2', '3']);
        expect(h.read().order, [0, 1, 2]);
      });

      test('keeps playing the same track when an earlier one is removed', () {
        final h = harness(4, startIndex: 2)..notifier.removeFromQueue(0);
        expect(h.read().currentSong?.id, '2');
      });
    });

    group('applyShuffle', () {
      test('restores natural order when switched off', () {
        final h = harness(5, startIndex: 3)
          ..notifier.applyShuffle(shuffle: true, random: Random(3))
          ..notifier.applyShuffle(shuffle: false);
        expect(h.read().order, [0, 1, 2, 3, 4]);
      });

      test('keeps the playing track at the front when switched on', () {
        final h = harness(5, startIndex: 3)
          ..notifier.applyShuffle(shuffle: true, random: Random(3));
        expect(h.read().order.first, 3);
        expect(h.read().currentSong?.id, '3');
      });
    });
  });

  group('pickAudioStreamUrl', () {
    Map<String, dynamic> format({
      required String mime,
      String? url,
      int bitrate = 0,
      String? cipher,
    }) => <String, dynamic>{
      'mimeType': mime,
      'url': ?url,
      'bitrate': bitrate,
      'signatureCipher': ?cipher,
    };

    test('prefers the highest-bitrate audio-only format', () {
      final url = pickAudioStreamUrl(<String, dynamic>{
        'adaptiveFormats': [
          format(mime: 'audio/mp4', url: 'low', bitrate: 64000),
          format(mime: 'audio/webm', url: 'high', bitrate: 160000),
          format(mime: 'video/mp4', url: 'video', bitrate: 900000),
        ],
      });
      expect(url, 'high');
    });

    test('skips formats whose URL is ciphered rather than returning null', () {
      final url = pickAudioStreamUrl(<String, dynamic>{
        'adaptiveFormats': [
          format(mime: 'audio/mp4', bitrate: 320000, cipher: 's=abc'),
          format(mime: 'audio/mp4', url: 'plain', bitrate: 128000),
        ],
      });
      expect(url, 'plain');
    });

    test('falls back to a muxed format when no audio-only stream exists', () {
      final url = pickAudioStreamUrl(<String, dynamic>{
        'adaptiveFormats': [format(mime: 'video/mp4', url: 'v', bitrate: 1)],
        'formats': [format(mime: 'video/mp4', url: 'muxed', bitrate: 500000)],
      });
      expect(url, 'muxed');
    });

    test('returns null when nothing is playable', () {
      expect(
        pickAudioStreamUrl(<String, dynamic>{
          'adaptiveFormats': [
            format(mime: 'audio/mp4', bitrate: 128000, cipher: 's=abc'),
          ],
        }),
        isNull,
      );
    });

    test('survives a streamingData block of the wrong shape', () {
      expect(pickAudioStreamUrl(<String, dynamic>{}), isNull);
      expect(
        pickAudioStreamUrl(<String, dynamic>{'adaptiveFormats': 'nonsense'}),
        isNull,
      );
      expect(
        pickAudioStreamUrl(<String, dynamic>{
          'adaptiveFormats': [1, 'two', null],
        }),
        isNull,
      );
    });

    test(
      'STANDARD picks ~128 kbps AAC (itag 140) instead of unstable mid-tier Opus',
      () {
        final url = pickAudioStreamUrl(<String, dynamic>{
          'adaptiveFormats': [
            <String, dynamic>{
              'itag': 251,
              'mimeType': 'audio/webm',
              'url': 'opus160',
              'bitrate': 160000,
            },
            <String, dynamic>{
              'itag': 140,
              'mimeType': 'audio/mp4',
              'url': 'aac130',
              'bitrate': 130000,
            },
            <String, dynamic>{
              'itag': 250,
              'mimeType': 'audio/webm',
              'url': 'opus79',
              'bitrate': 79000,
            },
            <String, dynamic>{
              'itag': 139,
              'mimeType': 'audio/mp4',
              'url': 'aac48',
              'bitrate': 48000,
            },
          ],
        }, quality: 'STANDARD');
        expect(url, 'aac130');
      },
    );
  });

  group('isPrematureCompletion', () {
    test('detects early cutoff on remote streams as premature', () {
      expect(
        isPrematureCompletion(
          position: const Duration(seconds: 35),
          duration: const Duration(seconds: 210),
          isDirect: false,
        ),
        isTrue,
      );
    });

    test('treats normal track end and local direct files as complete', () {
      expect(
        isPrematureCompletion(
          position: const Duration(seconds: 204),
          duration: const Duration(seconds: 210),
          isDirect: false,
        ),
        isFalse,
      );
      expect(
        isPrematureCompletion(
          position: const Duration(seconds: 35),
          duration: const Duration(seconds: 210),
          isDirect: true,
        ),
        isFalse,
      );
    });
  });

  group('ResolvedStream', () {
    test('treats a URL with no expiry as stale', () {
      expect(const ResolvedStream('https://x/y').isStale, isTrue);
    });

    test('treats a URL expiring far in the future as usable', () {
      final future =
          DateTime.now().add(const Duration(hours: 5)).millisecondsSinceEpoch ~/
          1000;
      expect(ResolvedStream('https://x/y?expire=$future').isStale, isFalse);
    });

    test('treats a URL that already expired as stale', () {
      final past =
          DateTime.now()
              .subtract(const Duration(hours: 1))
              .millisecondsSinceEpoch ~/
          1000;
      expect(ResolvedStream('https://x/y?expire=$past').isStale, isTrue);
    });
  });

  group('StreamProxy', () {
    test(
      'handles HEAD, seeks with 206, and streams full GET while bounding upstream chunks <= 512 KB',
      () async {
        final payload = List<int>.generate(700 * 1024, (i) => i % 251);
        final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => upstream.close(force: true));
        String? seenUserAgent;
        final upstreamRanges = <String>[];

        upstream.listen((req) async {
          seenUserAgent = req.headers.value(HttpHeaders.userAgentHeader);
          final range = req.headers.value(HttpHeaders.rangeHeader) ?? '';
          upstreamRanges.add(range);
          final m = RegExp(r'bytes=(\d+)-(\d+)').firstMatch(range);
          final start = int.parse(m!.group(1)!);
          final end = int.parse(m.group(2)!);
          expect(end - start + 1, lessThanOrEqualTo(512 * 1024));
          final slice = payload.sublist(start, end + 1);
          req.response.statusCode = HttpStatus.partialContent;
          req.response.headers.set(HttpHeaders.contentTypeHeader, 'audio/mp4');
          req.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes $start-$end/${payload.length}',
          );
          req.response.headers.set(
            HttpHeaders.contentLengthHeader,
            slice.length.toString(),
          );
          req.response.add(slice);
          await req.response.close();
        });

        final proxy = await StreamProxy.start();
        final localUrl = proxy.localUrlFor(
          'http://127.0.0.1:${upstream.port}/audio?clen=${payload.length}',
          userAgent: 'CustomClientUA/1.0',
        );

        final client = HttpClient();
        addTearDown(client.close);

        final headReq = await client.headUrl(Uri.parse(localUrl));
        final headRes = await headReq.close();
        final headBytes = await headRes.fold<int>(
          0,
          (sum, b) => sum + b.length,
        );
        expect(headRes.statusCode, HttpStatus.ok);
        expect(
          headRes.headers.value(HttpHeaders.contentLengthHeader),
          payload.length.toString(),
        );
        expect(headBytes, 0);

        // Full GET: downstream receives complete payload in one continuous 200
        // response while upstream only ever receives <= 512 KB range requests.
        upstreamRanges.clear();
        final getReq = await client.getUrl(Uri.parse(localUrl));
        final getRes = await getReq.close();
        final body = await getRes.fold<List<int>>(
          [],
          (acc, c) => acc..addAll(c),
        );
        expect(getRes.statusCode, HttpStatus.ok);
        expect(
          getRes.headers.value(HttpHeaders.contentLengthHeader),
          payload.length.toString(),
        );
        expect(body.length, payload.length);
        expect(body, payload);
        expect(upstreamRanges, [
          'bytes=0-${512 * 1024 - 1}',
          'bytes=${512 * 1024}-${payload.length - 1}',
        ]);
        expect(seenUserAgent, 'CustomClientUA/1.0');

        // Explicit open-ended seek range: downstream receives 206 covering
        // the full remaining range without stopping at 512 KB.
        const seekStart = 100000;
        final rangeReq = await client.getUrl(Uri.parse(localUrl));
        rangeReq.headers.set(HttpHeaders.rangeHeader, 'bytes=$seekStart-');
        final rangeRes = await rangeReq.close();
        final rangedBody = await rangeRes.fold<List<int>>(
          [],
          (acc, c) => acc..addAll(c),
        );
        expect(rangeRes.statusCode, HttpStatus.partialContent);
        expect(
          rangeRes.headers.value(HttpHeaders.contentRangeHeader),
          'bytes $seekStart-${payload.length - 1}/${payload.length}',
        );
        expect(rangedBody, payload.sublist(seekStart));
      },
    );

    test(
      'retries with default UA on 403 and recovers transient 503 mid-stream',
      () async {
        final seenUas = <String>[];
        final payload = List<int>.generate(600 * 1024, (i) => i % 251);
        final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(() => upstream.close(force: true));
        var secondChunkAttempts = 0;

        upstream.listen((req) async {
          final ua = req.headers.value(HttpHeaders.userAgentHeader) ?? '';
          seenUas.add(ua);
          if (ua == 'RejectedCustomUA/1.0') {
            req.response.statusCode = HttpStatus.forbidden;
            await req.response.close();
            return;
          }
          final range = req.headers.value(HttpHeaders.rangeHeader) ?? '';
          final m = RegExp(r'bytes=(\d+)-(\d+)').firstMatch(range);
          final start = int.parse(m!.group(1)!);
          final end = int.parse(m.group(2)!);
          if (start > 0 && secondChunkAttempts == 0) {
            secondChunkAttempts++;
            req.response.statusCode = HttpStatus.serviceUnavailable;
            await req.response.close();
            return;
          }
          final slice = payload.sublist(start, end + 1);
          req.response.statusCode = HttpStatus.partialContent;
          req.response.headers.set(HttpHeaders.contentTypeHeader, 'audio/webm');
          req.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes $start-$end/${payload.length}',
          );
          req.response.headers.set(
            HttpHeaders.contentLengthHeader,
            slice.length.toString(),
          );
          req.response.add(slice);
          await req.response.close();
        });

        final proxy = await StreamProxy.start();
        final localUrl = proxy.localUrlFor(
          'http://127.0.0.1:${upstream.port}/audio?clen=${payload.length}&c=VISIONOS',
          userAgent: 'RejectedCustomUA/1.0',
        );

        final client = HttpClient();
        addTearDown(client.close);
        final res = await (await client.getUrl(Uri.parse(localUrl))).close();
        final body = await res.fold<List<int>>([], (acc, c) => acc..addAll(c));
        expect(res.statusCode, HttpStatus.ok);
        expect(body.length, payload.length);
        expect(body, payload);
        expect(secondChunkAttempts, 1);
        expect(seenUas, [
          'RejectedCustomUA/1.0',
          'com.google.android.youtube/19.09.37 (Linux; U; Android 11) gzip',
          'com.google.android.youtube/19.09.37 (Linux; U; Android 11) gzip',
          'com.google.android.youtube/19.09.37 (Linux; U; Android 11) gzip',
        ]);
      },
    );
  });
}
