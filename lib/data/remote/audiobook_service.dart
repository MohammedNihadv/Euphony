import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:logging/logging.dart';

import '../../domain/audio_sources.dart';
import 'podcast_service.dart';

final _log = Logger('AudiobookService');

/// Client for the public-domain LibriVox audiobook API & chapter feeds.
class AudiobookService {
  AudiobookService({Dio? dio, PodcastService? podcastService})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 18),
              headers: const {
                'User-Agent':
                    'Euphony/1.0 (+https://github.com/MohammedNihadv/Euphony)',
                'Accept': 'application/json',
              },
            ),
          ),
      _podcastService = podcastService ?? PodcastService();

  static const _baseUrl = 'https://librivox.org/api/feed/audiobooks/';

  final Dio _dio;
  final PodcastService _podcastService;

  Future<List<Audiobook>> getFeaturedAudiobooks({int limit = 24}) async {
    try {
      final response = await _dio.get<dynamic>(
        _baseUrl,
        queryParameters: {
          'limit': limit,
          'offset': 0,
          'format': 'json',
          'extended': 1,
        },
      );
      return parseLibriVoxResponse(response.data);
    } catch (e) {
      _log.fine('LibriVox featured lookup failed: $e');
      return const [];
    }
  }

  Future<List<Audiobook>> searchAudiobooks(
    String query, {
    int limit = 25,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getFeaturedAudiobooks(limit: limit);

    // Search by title substring (^ prefix means substring match in LibriVox API).
    final titleResponse = await _dio.get<dynamic>(
      _baseUrl,
      queryParameters: {
        'title': '^$trimmed',
        'format': 'json',
        'extended': 1,
        'limit': limit,
      },
    );
    final byTitle = parseLibriVoxResponse(titleResponse.data);
    if (byTitle.isNotEmpty) return byTitle;

    // Fallback: search by author last name.
    try {
      final authorResponse = await _dio.get<dynamic>(
        _baseUrl,
        queryParameters: {
          'author': trimmed,
          'format': 'json',
          'extended': 1,
          'limit': limit,
        },
      );
      return parseLibriVoxResponse(authorResponse.data);
    } catch (_) {
      return const [];
    }
  }

  /// Resolves chapters from inline metadata or the audiobook's RSS feed.
  Future<List<AudiobookChapter>> fetchChapters(Audiobook book) async {
    if (book.chapters.isNotEmpty) return book.chapters;
    if (book.rssUrl.isEmpty) return const [];
    try {
      final parsed = await _podcastService.fetchFeed(book.rssUrl);
      return [
        for (var i = 0; i < parsed.episodes.length; i++)
          AudiobookChapter(
            id: parsed.episodes[i].id,
            bookId: book.id,
            bookTitle: book.title,
            title: parsed.episodes[i].title,
            audioUrl: parsed.episodes[i].audioUrl,
            author: book.author,
            artworkUrl: book.artworkUrl,
            duration: parsed.episodes[i].duration,
            trackNumber: i + 1,
          ),
      ];
    } catch (e) {
      _log.warning('Failed to fetch LibriVox chapters for ${book.id}: $e');
      return const [];
    }
  }

  static List<Audiobook> parseLibriVoxResponse(dynamic data) {
    dynamic decoded = data;
    if (decoded is String) {
      try {
        decoded = json.decode(decoded);
      } catch (_) {
        return const [];
      }
    }
    if (decoded is! Map<String, dynamic>) return const [];
    final books = decoded['books'];
    if (books is! List) return const [];

    final out = <Audiobook>[];
    for (final item in books) {
      if (item is! Map<String, dynamic>) continue;
      final parsed = _parseBook(item);
      if (parsed != null) out.add(parsed);
    }
    return out;
  }

  static Audiobook? _parseBook(Map<String, dynamic> json) {
    final id = json['id']?.toString().trim() ?? '';
    final title = (json['title'] as String?)?.trim() ?? '';
    if (id.isEmpty || title.isEmpty) return null;

    final authorsRaw = json['authors'];
    final authorNames = <String>[];
    if (authorsRaw is List) {
      for (final a in authorsRaw) {
        if (a is! Map<String, dynamic>) continue;
        final first = (a['first_name'] as String?)?.trim() ?? '';
        final last = (a['last_name'] as String?)?.trim() ?? '';
        final combined = [first, last].where((p) => p.isNotEmpty).join(' ');
        if (combined.isNotEmpty) authorNames.add(combined);
      }
    }
    final author = authorNames.join(', ');
    final rssUrl = (json['url_rss'] as String?)?.trim() ?? '';
    final artworkUrl = _archiveArtworkFromUrl(
      (json['url_iarchive'] as String?)?.trim() ?? '',
    );

    final sectionsRaw = json['sections'];
    final chapters = <AudiobookChapter>[];
    if (sectionsRaw is List) {
      for (var i = 0; i < sectionsRaw.length; i++) {
        final sec = sectionsRaw[i];
        if (sec is! Map<String, dynamic>) continue;
        final listenUrl = (sec['listen_url'] as String?)?.trim() ?? '';
        if (listenUrl.isEmpty) continue;
        final secId = sec['id']?.toString() ?? '${i + 1}';
        final secTitle =
            (sec['title'] as String?)?.trim() ?? 'Chapter ${i + 1}';
        final secNum =
            int.tryParse(sec['section_number']?.toString() ?? '') ?? (i + 1);
        final playtimeSec = int.tryParse(sec['playtime']?.toString() ?? '');
        chapters.add(
          AudiobookChapter(
            id: secId,
            bookId: id,
            bookTitle: title,
            title: secTitle,
            audioUrl: listenUrl,
            author: author,
            artworkUrl: artworkUrl,
            duration: playtimeSec != null && playtimeSec > 0
                ? Duration(seconds: playtimeSec)
                : null,
            trackNumber: secNum,
          ),
        );
      }
    }

    return Audiobook(
      id: 'librivox_$id',
      title: title,
      author: author,
      description: _stripHtml((json['description'] as String?) ?? ''),
      artworkUrl: artworkUrl,
      rssUrl: rssUrl,
      totalTime: (json['totaltime'] as String?)?.trim() ?? '',
      language: (json['language'] as String?)?.trim() ?? '',
      chapters: chapters,
    );
  }

  static String _archiveArtworkFromUrl(String archiveUrl) {
    if (archiveUrl.isEmpty) return '';
    final uri = Uri.tryParse(archiveUrl);
    if (uri == null || uri.pathSegments.isEmpty) return '';
    final identifier = uri.pathSegments.lastWhere(
      (s) => s.trim().isNotEmpty,
      orElse: () => '',
    );
    if (identifier.isEmpty) return '';
    return 'https://archive.org/services/img/$identifier';
  }

  static String _stripHtml(String input) {
    return input
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
