import 'package:dio/dio.dart';
import 'package:logging/logging.dart';

import '../../domain/audio_sources.dart';

final _log = Logger('RadioBrowserService');

/// Client for the community-driven Radio Browser open API (no API keys required).
class RadioBrowserService {
  RadioBrowserService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 12),
              headers: const {
                'User-Agent':
                    'Euphony/1.0 (+https://github.com/MohammedNihadv/Euphony)',
                'Accept': 'application/json',
              },
            ),
          );

  static const _mirrors = <String>[
    'https://de1.api.radio-browser.info',
    'https://fi1.api.radio-browser.info',
    'https://at1.api.radio-browser.info',
    'https://all.api.radio-browser.info',
  ];

  final Dio _dio;

  Future<List<RadioStation>> getTopStations({
    int limit = 40,
    String? countryCode,
    String? tag,
  }) async {
    final params = <String, dynamic>{
      'hidebroken': 'true',
      'order': 'votes',
      'reverse': 'true',
      'limit': limit,
      if (countryCode != null && countryCode.trim().isNotEmpty)
        'countrycode': countryCode.trim().toUpperCase(),
      if (tag != null && tag.trim().isNotEmpty) 'tag': tag.trim().toLowerCase(),
    };
    final data = await _getWithMirrors(
      '/json/stations/search',
      queryParameters: params,
    );
    return parseStationsJson(data);
  }

  Future<List<RadioStation>> searchStations(
    String query, {
    String? tag,
    String? countryCode,
    int limit = 50,
  }) async {
    final trimmed = query.trim();
    final params = <String, dynamic>{
      'hidebroken': 'true',
      'order': 'clickcount',
      'reverse': 'true',
      'limit': limit,
      if (trimmed.isNotEmpty) 'name': trimmed,
      if (tag != null && tag.trim().isNotEmpty) 'tag': tag.trim().toLowerCase(),
      if (countryCode != null && countryCode.trim().isNotEmpty)
        'countrycode': countryCode.trim().toUpperCase(),
    };
    final data = await _getWithMirrors(
      '/json/stations/search',
      queryParameters: params,
    );
    return parseStationsJson(data);
  }

  Future<List<String>> getPopularTags({int limit = 20}) async {
    try {
      final data = await _getWithMirrors(
        '/json/tags',
        queryParameters: {
          'order': 'stationcount',
          'reverse': 'true',
          'hidebroken': 'true',
          'limit': limit,
        },
      );
      if (data is! List) return const [];
      return data
          .whereType<Map<String, dynamic>>()
          .map((m) => (m['name'] as String?)?.trim() ?? '')
          .where((t) => t.isNotEmpty && t.length <= 24)
          .toList(growable: false);
    } catch (e) {
      _log.fine('Failed to fetch popular radio tags: $e');
      return const [];
    }
  }

  /// Registers a station click per Radio Browser community etiquette.
  Future<void> registerClick(String stationUuid) async {
    if (stationUuid.isEmpty) return;
    try {
      await _dio.get<dynamic>(
        '${_mirrors.first}/json/url/${Uri.encodeComponent(stationUuid)}',
      );
    } catch (_) {}
  }

  Future<dynamic> _getWithMirrors(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    Object? lastError;
    for (final host in _mirrors) {
      try {
        final response = await _dio.get<dynamic>(
          '$host$path',
          queryParameters: queryParameters,
        );
        if (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300) {
          return response.data;
        }
      } catch (e) {
        lastError = e;
        _log.fine('Radio Browser mirror $host failed: $e');
      }
    }
    throw Exception(
      'All Radio Browser mirrors failed${lastError != null ? ': $lastError' : '.'}',
    );
  }

  /// Parses raw Radio Browser API JSON list into valid HTTPS/HTTP stations.
  static List<RadioStation> parseStationsJson(dynamic data) {
    if (data is! List) return const [];
    final seenUrls = <String>{};
    final out = <RadioStation>[];
    for (final item in data) {
      if (item is! Map<String, dynamic>) continue;
      final station = RadioStation.fromApiJson(item);
      if (station == null) continue;
      final uri = Uri.tryParse(station.streamUrl);
      if (uri == null ||
          (!uri.isScheme('http') && !uri.isScheme('https')) ||
          seenUrls.contains(station.streamUrl)) {
        continue;
      }
      seenUrls.add(station.streamUrl);
      out.add(station);
    }
    return out;
  }
}
