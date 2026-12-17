import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:euphony/core/result.dart';
import 'package:euphony/data/remote/innertube/innertube_client.dart';
import 'package:euphony/data/remote/innertube/player_client_config.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);
}

ResponseBody _jsonBody(Map<String, dynamic> data, {int status = 200}) {
  return ResponseBody.fromString(
    json.encode(data),
    status,
    headers: {
      Headers.contentTypeHeader: ['application/json'],
    },
  );
}

void main() {
  group('PlayerClientConfig', () {
    test('rejects non-YouTube hosts and parses valid profiles', () {
      final parsed = parsePlayerClientConfig({
        'version': 1,
        'clients': [
          {
            'clientName': 'EVIL',
            'clientVersion': '1.0',
            'userAgent': 'UA',
            'host': 'https://evil.example.com/',
          },
          {
            'clientName': 'VISIONOS',
            'clientVersion': '1.03',
            'userAgent': 'Safari',
            'host': 'https://www.youtube.com/',
            'requiresFreshVisitorId': true,
          },
        ],
      });
      expect(parsed, isNotNull);
      expect(parsed!.length, 1);
      expect(parsed.first.clientName, 'VISIONOS');
      expect(parsed.first.clientVersion, '1.03');
      expect(parsed.first.requiresFreshVisitorId, isTrue);
    });
  });

  group('InnertubeClient.player', () {
    test(
      'uses IOS_PRODUCER first and sends visitorData on player requests',
      () async {
        final seenClients = <String>[];
        final seenVisitorIds = <String?>[];

        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((options) async {
          if (options.path.contains('visitor_id')) {
            return _jsonBody({
              'responseContext': {'visitorData': 'FRESH_VISITOR'},
            });
          }
          if (options.method == 'GET') {
            return ResponseBody.fromString(
              'ytcfg.set({"VISITOR_DATA":"SCRAPED_VISITOR"});',
              200,
            );
          }
          final body = options.data as Map<String, dynamic>;
          final client =
              (body['context'] as Map<String, dynamic>)['client']
                  as Map<String, dynamic>;
          seenClients.add(client['clientName'] as String);
          seenVisitorIds.add(client['visitorData'] as String?);
          return _jsonBody({
            'playabilityStatus': {'status': 'OK'},
            'streamingData': {
              'adaptiveFormats': [
                {
                  'itag': 140,
                  'mimeType': 'audio/mp4',
                  'url': 'https://cdn/140',
                },
              ],
            },
          });
        });

        final client = InnertubeClient(
          dio: dio,
          enableRemoteClientConfig: false,
        );
        final res = await client.player('test123');
        expect(res, isA<Ok<Map<String, dynamic>>>());
        expect(seenClients, ['IOS_PRODUCER']);
        expect(seenVisitorIds, ['SCRAPED_VISITOR']);
      },
    );

    test(
      'refreshes visitorData and retries IOS_PRODUCER on LOGIN_REQUIRED',
      () async {
        var attempts = 0;
        final store = MemoryVisitorIdStore();
        await store.write(
          'STALE_VISITOR',
          DateTime.now().add(const Duration(days: 1)),
        );

        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((options) async {
          if (options.path.contains('visitor_id')) {
            return _jsonBody({
              'responseContext': {'visitorData': 'FRESH_VISITOR'},
            });
          }
          final body = options.data as Map<String, dynamic>;
          final c =
              (body['context'] as Map<String, dynamic>)['client']
                  as Map<String, dynamic>;
          if (c['clientName'] == 'IOS_PRODUCER') {
            attempts++;
            if (attempts == 1) {
              expect(c['visitorData'], 'STALE_VISITOR');
              return _jsonBody({
                'playabilityStatus': {'status': 'LOGIN_REQUIRED'},
              });
            }
            expect(c['visitorData'], 'FRESH_VISITOR');
            return _jsonBody({
              'playabilityStatus': {'status': 'OK'},
              'streamingData': {
                'adaptiveFormats': [
                  {
                    'itag': 140,
                    'mimeType': 'audio/mp4',
                    'url': 'https://cdn/140',
                  },
                ],
              },
            });
          }
          throw StateError('Unexpected client: ${c['clientName']}');
        });

        final client = InnertubeClient(
          dio: dio,
          visitorIdStore: store,
          enableRemoteClientConfig: false,
        );
        final res = await client.player('test123');
        expect(res, isA<Ok<Map<String, dynamic>>>());
        expect(attempts, 2);
        expect(store.read(), 'FRESH_VISITOR');
      },
    );

    test('falls back to VISIONOS when IOS_PRODUCER is unplayable', () async {
      final seenClients = <String>[];

      final dio = Dio();
      dio.httpClientAdapter = _StubAdapter((options) async {
        if (options.method == 'GET') {
          return ResponseBody.fromString(
            'ytcfg.set({"VISITOR_DATA":"SCRAPED_VISITOR"});',
            200,
          );
        }
        final body = options.data as Map<String, dynamic>;
        final c =
            (body['context'] as Map<String, dynamic>)['client']
                as Map<String, dynamic>;
        final name = c['clientName'] as String;
        seenClients.add(name);
        if (name == 'IOS_PRODUCER') {
          return _jsonBody({
            'playabilityStatus': {'status': 'UNPLAYABLE'},
          });
        }
        return _jsonBody({
          'playabilityStatus': {'status': 'OK'},
          'streamingData': {
            'adaptiveFormats': [
              {
                'itag': 251,
                'mimeType': 'audio/webm',
                'url': 'https://cdn/vision251',
              },
            ],
          },
        });
      });

      final client = InnertubeClient(dio: dio, enableRemoteClientConfig: false);
      final res = await client.player('kids123');
      expect(res, isA<Ok<Map<String, dynamic>>>());
      expect(seenClients, ['IOS_PRODUCER', 'VISIONOS']);
    });

    test(
      'skips excluded clients and maps stream URLs to profile user-agent',
      () async {
        final seenClients = <String>[];

        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((options) async {
          if (options.method == 'GET') {
            return ResponseBody.fromString(
              'ytcfg.set({"VISITOR_DATA":"SCRAPED_VISITOR"});',
              200,
            );
          }
          final body = options.data as Map<String, dynamic>;
          final c =
              (body['context'] as Map<String, dynamic>)['client']
                  as Map<String, dynamic>;
          seenClients.add(c['clientName'] as String);
          return _jsonBody({
            'playabilityStatus': {'status': 'OK'},
            'streamingData': {
              'adaptiveFormats': [
                {
                  'itag': 251,
                  'mimeType': 'audio/webm',
                  'url': 'https://cdn/p?c=VISIONOS',
                },
              ],
            },
          });
        });

        final client = InnertubeClient(
          dio: dio,
          enableRemoteClientConfig: false,
        );
        final res = await client.player(
          'test123',
          excludeClients: {'IOS_PRODUCER'},
        );
        expect(res, isA<Ok<Map<String, dynamic>>>());
        expect(seenClients, ['VISIONOS']);
        expect(
          client.userAgentForStreamUrl(
            'https://rr1.googlevideo.com/videoplayback?c=VISIONOS',
          ),
          contains('Safari/605.1.15'),
        );
        expect(
          client.userAgentForStreamUrl(
            'https://rr1.googlevideo.com/videoplayback?c=IOS_PRODUCER',
          ),
          contains('youtubeproducer'),
        );
        expect(
          client.userAgentForStreamUrl(
            'https://rr1.googlevideo.com/videoplayback?c=OTHER',
          ),
          isNull,
        );
      },
    );

    test(
      'self-heals by fetching remote player_clients.json when defaults fail',
      () async {
        final seenClients = <String>[];
        final configStore = MemoryPlayerClientConfigStore();
        final now = DateTime(2026, 12, 12, 12);
        // Mark cache fresh initially so initialise() background refresh is skipped
        await configStore.write(defaultPlayerClients, now);

        final dio = Dio();
        dio.httpClientAdapter = _StubAdapter((options) async {
          if (options.path.contains('player_clients.json')) {
            return _jsonBody({
              'version': 2,
              'clients': [
                {
                  'clientName': 'NEW_WORKING_CLIENT',
                  'clientVersion': '9.99',
                  'userAgent': 'CustomUA/9.99',
                  'host': 'https://www.youtube.com/',
                },
              ],
            });
          }
          if (options.method == 'GET') {
            return ResponseBody.fromString(
              'ytcfg.set({"VISITOR_DATA":"SCRAPED_VISITOR"});',
              200,
            );
          }
          final body = options.data as Map<String, dynamic>;
          final c =
              (body['context'] as Map<String, dynamic>)['client']
                  as Map<String, dynamic>;
          final name = c['clientName'] as String;
          seenClients.add(name);
          if (name == 'NEW_WORKING_CLIENT') {
            return _jsonBody({
              'playabilityStatus': {'status': 'OK'},
              'streamingData': {
                'adaptiveFormats': [
                  {
                    'itag': 140,
                    'mimeType': 'audio/mp4',
                    'url': 'https://cdn/new',
                  },
                ],
              },
            });
          }
          return _jsonBody({
            'playabilityStatus': {'status': 'UNPLAYABLE'},
          });
        });

        final client = InnertubeClient(
          dio: dio,
          playerClientConfigStore: configStore,
          clock: () => now,
        );
        final res = await client.player('vid123');
        expect(res, isA<Ok<Map<String, dynamic>>>());
        expect(seenClients, ['IOS_PRODUCER', 'VISIONOS', 'NEW_WORKING_CLIENT']);
        expect(configStore.read()?.single.clientName, 'NEW_WORKING_CLIENT');
      },
    );
  });
}
