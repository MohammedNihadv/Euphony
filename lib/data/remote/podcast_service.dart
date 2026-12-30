import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:xml/xml.dart';

import '../../domain/audio_sources.dart';

final _log = Logger('PodcastService');

/// Podcast search (iTunes public directory) & RSS/Atom XML feed parser.
class PodcastService {
  PodcastService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 18),
              headers: const {
                'User-Agent':
                    'Euphony/1.0 (+https://github.com/MohammedNihadv/Euphony)',
                'Accept':
                    'application/rss+xml, application/xml, text/xml, application/json, */*',
              },
            ),
          );

  final Dio _dio;

  Future<List<PodcastShow>> searchPodcasts(
    String query, {
    int limit = 25,
    String country = 'US',
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];

    // Direct RSS URL pasted into search box
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final parsed = await fetchFeed(trimmed);
      if (parsed.show != null) return [parsed.show!];
      return const [];
    }

    final response = await _dio.get<dynamic>(
      'https://itunes.apple.com/search',
      queryParameters: {
        'media': 'podcast',
        'entity': 'podcast',
        'term': trimmed,
        'limit': limit,
        'country': country,
      },
    );
    return parseItunesSearchResponse(response.data);
  }

  /// Fetches popular discovery podcasts for the initial explore view.
  Future<List<PodcastShow>> getFeaturedPodcasts({String country = 'US'}) async {
    try {
      final response = await _dio.get<dynamic>(
        'https://itunes.apple.com/search',
        queryParameters: {
          'media': 'podcast',
          'entity': 'podcast',
          'term': 'technology science music culture',
          'limit': 24,
          'country': country,
        },
      );
      return parseItunesSearchResponse(response.data);
    } catch (e) {
      _log.fine('Featured podcast lookup failed: $e');
      return const [];
    }
  }

  Future<({PodcastShow? show, List<PodcastEpisode> episodes})> fetchFeed(
    String feedUrl, {
    PodcastShow? fallbackShow,
  }) async {
    final response = await _dio.get<String>(
      feedUrl,
      options: Options(responseType: ResponseType.plain),
    );
    final xmlBody = response.data ?? '';
    return parseRssXml(xmlBody, feedUrl: feedUrl, fallbackShow: fallbackShow);
  }

  static List<PodcastShow> parseItunesSearchResponse(dynamic data) {
    dynamic decoded = data;
    if (decoded is String) {
      try {
        decoded = json.decode(decoded);
      } catch (_) {
        return const [];
      }
    }
    if (decoded is! Map<String, dynamic>) return const [];
    final results = decoded['results'];
    if (results is! List) return const [];
    return results
        .whereType<Map<String, dynamic>>()
        .map(PodcastShow.fromItunesJson)
        .whereType<PodcastShow>()
        .toList(growable: false);
  }

  /// Parses an RSS 2.0 or Atom podcast XML feed into a [PodcastShow] and its
  /// [PodcastEpisode] list.
  static ({PodcastShow? show, List<PodcastEpisode> episodes}) parseRssXml(
    String xmlString, {
    required String feedUrl,
    PodcastShow? fallbackShow,
  }) {
    if (xmlString.trim().isEmpty) {
      return (show: fallbackShow, episodes: const []);
    }

    final document = XmlDocument.parse(xmlString);
    final rssChannel = document
        .findAllElements('channel')
        .cast<XmlElement?>()
        .firstWhere((_) => true, orElse: () => null);

    if (rssChannel != null) {
      return _parseRssChannel(
        rssChannel,
        feedUrl: feedUrl,
        fallbackShow: fallbackShow,
      );
    }

    final atomFeed = document.rootElement;
    if (atomFeed.name.local == 'feed') {
      return _parseAtomFeed(
        atomFeed,
        feedUrl: feedUrl,
        fallbackShow: fallbackShow,
      );
    }

    return (show: fallbackShow, episodes: const []);
  }

  static ({PodcastShow show, List<PodcastEpisode> episodes}) _parseRssChannel(
    XmlElement channel, {
    required String feedUrl,
    PodcastShow? fallbackShow,
  }) {
    final showTitle =
        _firstDirectText(channel, 'title') ?? fallbackShow?.title ?? 'Podcast';
    final author =
        _firstDirectText(channel, 'author') ??
        _firstDirectText(channel, 'managingEditor') ??
        fallbackShow?.author ??
        '';
    final description = _stripHtml(
      _firstDirectText(channel, 'description') ??
          _firstDirectText(channel, 'subtitle') ??
          fallbackShow?.description ??
          '',
    );
    final artwork = _extractImageUrl(channel) ?? fallbackShow?.artworkUrl ?? '';
    final genre = _extractItunesCategory(channel) ?? fallbackShow?.genre ?? '';
    final showId = fallbackShow?.id ?? fnv1aHex(feedUrl);

    final show = PodcastShow(
      id: showId,
      title: showTitle,
      feedUrl: feedUrl,
      author: author,
      artworkUrl: artwork,
      description: description,
      genre: genre,
    );

    final episodes = <PodcastEpisode>[];
    var idx = 0;
    for (final item in channel.findElements('item')) {
      idx++;
      final epTitle = _firstDirectText(item, 'title') ?? 'Episode $idx';
      final audioUrl = _extractAudioUrl(item);
      if (audioUrl == null || audioUrl.isEmpty) continue;

      final guid = _firstDirectText(item, 'guid') ?? '$audioUrl#$idx';
      final epAuthor =
          _firstDirectText(item, 'author') ??
          (author.isNotEmpty ? author : showTitle);
      final epArtwork = _extractImageUrl(item) ?? artwork;
      final rawDur = _firstDirectText(item, 'duration');
      final duration = parsePodcastDuration(rawDur);
      final pubDateRaw = _firstDirectText(item, 'pubDate');
      final publishedAt = parseFlexibleDate(pubDateRaw);
      final epDesc = _stripHtml(
        _firstDirectText(item, 'description') ??
            _firstDirectText(item, 'summary') ??
            '',
      );

      episodes.add(
        PodcastEpisode(
          id: guid,
          podcastId: showId,
          podcastTitle: showTitle,
          title: epTitle,
          audioUrl: audioUrl,
          author: epAuthor,
          artworkUrl: epArtwork,
          duration: duration,
          publishedAt: publishedAt,
          description: epDesc,
          feedUrl: feedUrl,
        ),
      );
    }

    return (show: show, episodes: episodes);
  }

  static ({PodcastShow show, List<PodcastEpisode> episodes}) _parseAtomFeed(
    XmlElement feed, {
    required String feedUrl,
    PodcastShow? fallbackShow,
  }) {
    final showTitle =
        _firstDirectText(feed, 'title') ?? fallbackShow?.title ?? 'Podcast';
    final author =
        feed
            .findElements('author')
            .map((a) => _firstDirectText(a, 'name'))
            .whereType<String>()
            .firstOrNull ??
        fallbackShow?.author ??
        '';
    final artwork = _extractImageUrl(feed) ?? fallbackShow?.artworkUrl ?? '';
    final showId = fallbackShow?.id ?? fnv1aHex(feedUrl);

    final show = PodcastShow(
      id: showId,
      title: showTitle,
      feedUrl: feedUrl,
      author: author,
      artworkUrl: artwork,
      description: _stripHtml(
        _firstDirectText(feed, 'subtitle') ?? fallbackShow?.description ?? '',
      ),
      genre: fallbackShow?.genre ?? '',
    );

    final episodes = <PodcastEpisode>[];
    var idx = 0;
    for (final entry in feed.findElements('entry')) {
      idx++;
      final epTitle = _firstDirectText(entry, 'title') ?? 'Episode $idx';
      final audioUrl = _extractAudioUrl(entry);
      if (audioUrl == null || audioUrl.isEmpty) continue;
      final id = _firstDirectText(entry, 'id') ?? '$audioUrl#$idx';
      final publishedAt = parseFlexibleDate(
        _firstDirectText(entry, 'published') ??
            _firstDirectText(entry, 'updated'),
      );
      episodes.add(
        PodcastEpisode(
          id: id,
          podcastId: showId,
          podcastTitle: showTitle,
          title: epTitle,
          audioUrl: audioUrl,
          author: author,
          artworkUrl: _extractImageUrl(entry) ?? artwork,
          duration: parsePodcastDuration(_firstDirectText(entry, 'duration')),
          publishedAt: publishedAt,
          description: _stripHtml(
            _firstDirectText(entry, 'summary') ??
                _firstDirectText(entry, 'content') ??
                '',
          ),
          feedUrl: feedUrl,
        ),
      );
    }

    return (show: show, episodes: episodes);
  }

  static String? _firstDirectText(XmlElement parent, String localName) {
    for (final child in parent.childElements) {
      if (child.name.local == localName) {
        final text = child.innerText.trim();
        if (text.isNotEmpty) return text;
      }
    }
    return null;
  }

  static String? _extractImageUrl(XmlElement parent) {
    for (final child in parent.childElements) {
      if (child.name.local == 'image' || child.name.local == 'thumbnail') {
        final href = child.getAttribute('href') ?? child.getAttribute('url');
        if (href != null && href.trim().isNotEmpty) return href.trim();
        final urlChild = _firstDirectText(child, 'url');
        if (urlChild != null && urlChild.isNotEmpty) return urlChild;
      }
    }
    return null;
  }

  static String? _extractItunesCategory(XmlElement parent) {
    for (final child in parent.childElements) {
      if (child.name.local == 'category') {
        final text = child.getAttribute('text')?.trim();
        if (text != null && text.isNotEmpty) return text;
      }
    }
    return null;
  }

  static String? _extractAudioUrl(XmlElement item) {
    // 1. Prefer <enclosure url="..." type="audio/..." />
    for (final child in item.childElements) {
      if (child.name.local == 'enclosure') {
        final url = child.getAttribute('url')?.trim();
        final type = (child.getAttribute('type') ?? '').toLowerCase();
        if (url != null && url.isNotEmpty) {
          if (type.isEmpty ||
              type.startsWith('audio/') ||
              _looksAudioUrl(url)) {
            return url;
          }
        }
      }
    }
    // 2. Fallback to any <enclosure> URL, Atom <link rel="enclosure">, or <media:content>
    for (final child in item.childElements) {
      if (child.name.local == 'enclosure') {
        final url = child.getAttribute('url')?.trim();
        if (url != null && url.isNotEmpty) return url;
      }
      if (child.name.local == 'link' &&
          child.getAttribute('rel') == 'enclosure') {
        final href = child.getAttribute('href')?.trim();
        if (href != null && href.isNotEmpty) return href;
      }
      if (child.name.local == 'content') {
        final url = child.getAttribute('url')?.trim();
        if (url != null && url.isNotEmpty) return url;
      }
    }
    return null;
  }

  static bool _looksAudioUrl(String url) {
    final lower = url.toLowerCase();
    return lower.contains('.mp3') ||
        lower.contains('.m4a') ||
        lower.contains('.m4b') ||
        lower.contains('.ogg') ||
        lower.contains('.opus') ||
        lower.contains('.aac') ||
        lower.contains('.wav');
  }

  /// Parses `HH:MM:SS`, `MM:SS`, or raw integer seconds into a [Duration].
  static Duration? parsePodcastDuration(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!trimmed.contains(':')) {
      final secs = int.tryParse(trimmed);
      if (secs != null && secs > 0) return Duration(seconds: secs);
      return null;
    }
    final parts = trimmed
        .split(':')
        .map((p) => int.tryParse(p.trim()))
        .toList();
    if (parts.any((p) => p == null)) return null;
    if (parts.length == 2) {
      return Duration(minutes: parts[0]!, seconds: parts[1]!);
    }
    if (parts.length == 3) {
      return Duration(hours: parts[0]!, minutes: parts[1]!, seconds: parts[2]!);
    }
    return null;
  }

  /// Parses ISO-8601 dates as well as common RFC-822 RSS `pubDate` strings.
  static DateTime? parseFlexibleDate(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;

    // Parse RFC-2822 e.g. "Tue, 14 Oct 2025 08:30:00 +0000"
    final match = RegExp(
      r'(?:[A-Za-z]{3},\s*)?(\d{1,2})\s+([A-Za-z]{3})\s+(\d{4})(?:\s+(\d{2}):(\d{2})(?::(\d{2}))?)?',
    ).firstMatch(trimmed);
    if (match == null) return null;

    const months = <String, int>{
      'jan': 1,
      'feb': 2,
      'mar': 3,
      'apr': 4,
      'may': 5,
      'jun': 6,
      'jul': 7,
      'aug': 8,
      'sep': 9,
      'oct': 10,
      'nov': 11,
      'dec': 12,
    };
    final day = int.tryParse(match.group(1)!) ?? 1;
    final month = months[match.group(2)!.toLowerCase()];
    final year = int.tryParse(match.group(3)!) ?? 2000;
    if (month == null) return null;
    final hour = int.tryParse(match.group(4) ?? '0') ?? 0;
    final minute = int.tryParse(match.group(5) ?? '0') ?? 0;
    final second = int.tryParse(match.group(6) ?? '0') ?? 0;
    return DateTime.utc(year, month, day, hour, minute, second);
  }

  static String _stripHtml(String input) {
    return input
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
