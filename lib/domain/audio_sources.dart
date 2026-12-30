import 'package:meta/meta.dart';

import 'artist_ref.dart';
import 'song.dart';

/// Produces a filesystem-safe identifier fragment for offline caching / IDs.
String safeSourceId(String raw) {
  final cleaned = raw.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  if (cleaned.length <= 48) return cleaned;
  return '${cleaned.substring(0, 32)}_${fnv1aHex(raw)}';
}

/// Deterministic 32-bit FNV-1a hex hash used for stable local file/URL IDs.
String fnv1aHex(String input) {
  var hash = 0x811c9dc5;
  for (final unit in input.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

/// A live internet radio station sourced from Radio Browser.
@immutable
class RadioStation {
  const RadioStation({
    required this.stationUuid,
    required this.name,
    required this.streamUrl,
    this.favicon = '',
    this.country = '',
    this.countryCode = '',
    this.language = '',
    this.tags = const [],
    this.codec = '',
    this.bitrate = 0,
    this.votes = 0,
    this.homepage = '',
  });

  final String stationUuid;
  final String name;
  final String streamUrl;
  final String favicon;
  final String country;
  final String countryCode;
  final String language;
  final List<String> tags;
  final String codec;
  final int bitrate;
  final int votes;
  final String homepage;

  String get subtitle {
    final parts = <String>[
      if (country.isNotEmpty) country,
      if (codec.isNotEmpty && bitrate > 0)
        '$codec · ${bitrate}kbps'
      else if (codec.isNotEmpty)
        codec
      else if (bitrate > 0)
        '${bitrate}kbps',
    ];
    return parts.isNotEmpty ? parts.join(' · ') : 'Live Radio';
  }

  Song toSong() => Song(
    id: 'radio_${safeSourceId(stationUuid)}',
    title: name,
    artists: [ArtistRef(name: subtitle)],
    kind: SongKind.radio,
    albumTitle: tags.isNotEmpty
        ? tags.take(2).join(', ')
        : (country.isNotEmpty ? country : 'Live Radio'),
    artworkUrl: favicon.isNotEmpty ? favicon : null,
    streamUrl: streamUrl,
    isLive: true,
    feedUrl: homepage.isNotEmpty ? homepage : null,
  );

  static RadioStation? fromApiJson(Map<String, dynamic> json) {
    final resolved = (json['url_resolved'] as String?)?.trim();
    final rawUrl = (json['url'] as String?)?.trim();
    final streamUrl = (resolved != null && resolved.isNotEmpty)
        ? resolved
        : (rawUrl ?? '');
    final name = (json['name'] as String?)?.trim() ?? '';
    final uuid = (json['stationuuid'] as String?)?.trim() ?? '';
    if (uuid.isEmpty || name.isEmpty || streamUrl.isEmpty) return null;

    final rawTags = (json['tags'] as String?) ?? '';
    final parsedTags = rawTags
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList(growable: false);

    return RadioStation(
      stationUuid: uuid,
      name: name,
      streamUrl: streamUrl,
      favicon: (json['favicon'] as String?)?.trim() ?? '',
      country: (json['country'] as String?)?.trim() ?? '',
      countryCode: (json['countrycode'] as String?)?.trim() ?? '',
      language: (json['language'] as String?)?.trim() ?? '',
      tags: parsedTags,
      codec: (json['codec'] as String?)?.trim() ?? '',
      bitrate: (json['bitrate'] as num?)?.toInt() ?? 0,
      votes: (json['votes'] as num?)?.toInt() ?? 0,
      homepage: (json['homepage'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'stationuuid': stationUuid,
    'name': name,
    'url': streamUrl,
    'favicon': favicon,
    'country': country,
    'countrycode': countryCode,
    'language': language,
    'tags': tags.join(','),
    'codec': codec,
    'bitrate': bitrate,
    'votes': votes,
    'homepage': homepage,
  };

  static RadioStation? fromJson(Map<String, dynamic> json) => fromApiJson(json);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RadioStation && stationUuid == other.stationUuid;

  @override
  int get hashCode => stationUuid.hashCode;
}

/// A subscribed or searched podcast series.
@immutable
class PodcastShow {
  const PodcastShow({
    required this.id,
    required this.title,
    required this.feedUrl,
    this.author = '',
    this.artworkUrl = '',
    this.description = '',
    this.genre = '',
  });

  final String id;
  final String title;
  final String feedUrl;
  final String author;
  final String artworkUrl;
  final String description;
  final String genre;

  static PodcastShow? fromItunesJson(Map<String, dynamic> json) {
    final feedUrl = (json['feedUrl'] as String?)?.trim() ?? '';
    final title =
        (json['collectionName'] as String?)?.trim() ??
        (json['trackName'] as String?)?.trim() ??
        '';
    if (feedUrl.isEmpty || title.isEmpty) return null;

    final rawId = json['collectionId']?.toString() ?? fnv1aHex(feedUrl);
    return PodcastShow(
      id: rawId,
      title: title,
      feedUrl: feedUrl,
      author: (json['artistName'] as String?)?.trim() ?? '',
      artworkUrl:
          (json['artworkUrl600'] as String?)?.trim() ??
          (json['artworkUrl100'] as String?)?.trim() ??
          '',
      genre: (json['primaryGenreName'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'feedUrl': feedUrl,
    'author': author,
    'artworkUrl': artworkUrl,
    'description': description,
    'genre': genre,
  };

  static PodcastShow? fromJson(Map<String, dynamic> json) {
    final feedUrl = (json['feedUrl'] as String?)?.trim() ?? '';
    final title = (json['title'] as String?)?.trim() ?? '';
    final id = (json['id'] as String?)?.trim() ?? fnv1aHex(feedUrl);
    if (feedUrl.isEmpty || title.isEmpty) return null;
    return PodcastShow(
      id: id,
      title: title,
      feedUrl: feedUrl,
      author: (json['author'] as String?)?.trim() ?? '',
      artworkUrl: (json['artworkUrl'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      genre: (json['genre'] as String?)?.trim() ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PodcastShow && feedUrl == other.feedUrl;

  @override
  int get hashCode => feedUrl.hashCode;
}

/// An individual playable episode from a podcast RSS feed.
@immutable
class PodcastEpisode {
  const PodcastEpisode({
    required this.id,
    required this.podcastId,
    required this.podcastTitle,
    required this.title,
    required this.audioUrl,
    this.author = '',
    this.artworkUrl = '',
    this.duration,
    this.publishedAt,
    this.description = '',
    this.feedUrl = '',
  });

  final String id;
  final String podcastId;
  final String podcastTitle;
  final String title;
  final String audioUrl;
  final String author;
  final String artworkUrl;
  final Duration? duration;
  final DateTime? publishedAt;
  final String description;
  final String feedUrl;

  String get mediaSongId =>
      'podcast_${safeSourceId(podcastId)}_${safeSourceId(id)}';

  Song toSong() => Song(
    id: mediaSongId,
    title: title,
    artists: [ArtistRef(name: author.isNotEmpty ? author : podcastTitle)],
    kind: SongKind.episode,
    albumId: podcastId,
    albumTitle: podcastTitle,
    artworkUrl: artworkUrl.isNotEmpty ? artworkUrl : null,
    duration: duration,
    streamUrl: audioUrl,
    feedUrl: feedUrl.isNotEmpty ? feedUrl : null,
  );
}

/// A chapter/file inside a local or public-domain audiobook.
@immutable
class AudiobookChapter {
  const AudiobookChapter({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.title,
    required this.audioUrl,
    this.author = '',
    this.artworkUrl = '',
    this.duration,
    this.trackNumber = 1,
    this.localPath,
  });

  final String id;
  final String bookId;
  final String bookTitle;
  final String title;
  final String audioUrl;
  final String author;
  final String artworkUrl;
  final Duration? duration;
  final int trackNumber;
  final String? localPath;

  String get mediaSongId =>
      'audiobook_${safeSourceId(bookId)}_${safeSourceId(id)}';

  Song toSong() => Song(
    id: mediaSongId,
    title: title,
    artists: [ArtistRef(name: author.isNotEmpty ? author : bookTitle)],
    kind: SongKind.audiobook,
    albumId: bookId,
    albumTitle: bookTitle,
    artworkUrl: artworkUrl.isNotEmpty ? artworkUrl : null,
    duration: duration,
    trackNumber: trackNumber,
    streamUrl: audioUrl,
    localPath: localPath,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'bookId': bookId,
    'bookTitle': bookTitle,
    'title': title,
    'audioUrl': audioUrl,
    'author': author,
    'artworkUrl': artworkUrl,
    'durationSeconds': duration?.inSeconds,
    'trackNumber': trackNumber,
    'localPath': localPath,
  };

  static AudiobookChapter? fromJson(Map<String, dynamic> json) {
    final audioUrl = (json['audioUrl'] as String?)?.trim() ?? '';
    final title = (json['title'] as String?)?.trim() ?? '';
    final id = (json['id'] as String?)?.trim() ?? '';
    final bookId = (json['bookId'] as String?)?.trim() ?? '';
    final bookTitle = (json['bookTitle'] as String?)?.trim() ?? '';
    if (audioUrl.isEmpty || title.isEmpty || id.isEmpty) return null;
    final durSec = (json['durationSeconds'] as num?)?.toInt();
    return AudiobookChapter(
      id: id,
      bookId: bookId,
      bookTitle: bookTitle,
      title: title,
      audioUrl: audioUrl,
      author: (json['author'] as String?)?.trim() ?? '',
      artworkUrl: (json['artworkUrl'] as String?)?.trim() ?? '',
      duration: durSec != null ? Duration(seconds: durSec) : null,
      trackNumber: (json['trackNumber'] as num?)?.toInt() ?? 1,
      localPath: (json['localPath'] as String?)?.trim(),
    );
  }
}

/// An audiobook from LibriVox or imported local `.m4b`/folder audio files.
@immutable
class Audiobook {
  const Audiobook({
    required this.id,
    required this.title,
    this.author = '',
    this.description = '',
    this.artworkUrl = '',
    this.rssUrl = '',
    this.totalTime = '',
    this.language = '',
    this.isLocal = false,
    this.chapters = const [],
  });

  final String id;
  final String title;
  final String author;
  final String description;
  final String artworkUrl;
  final String rssUrl;
  final String totalTime;
  final String language;
  final bool isLocal;
  final List<AudiobookChapter> chapters;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'description': description,
    'artworkUrl': artworkUrl,
    'rssUrl': rssUrl,
    'totalTime': totalTime,
    'language': language,
    'isLocal': isLocal,
    'chapters': chapters.map((c) => c.toJson()).toList(),
  };

  static Audiobook? fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim() ?? '';
    final title = (json['title'] as String?)?.trim() ?? '';
    if (id.isEmpty || title.isEmpty) return null;
    final rawChapters = (json['chapters'] as List<dynamic>?) ?? const [];
    final parsedChapters = rawChapters
        .whereType<Map<String, dynamic>>()
        .map(AudiobookChapter.fromJson)
        .whereType<AudiobookChapter>()
        .toList(growable: false);
    return Audiobook(
      id: id,
      title: title,
      author: (json['author'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      artworkUrl: (json['artworkUrl'] as String?)?.trim() ?? '',
      rssUrl: (json['rssUrl'] as String?)?.trim() ?? '',
      totalTime: (json['totalTime'] as String?)?.trim() ?? '',
      language: (json['language'] as String?)?.trim() ?? '',
      isLocal: json['isLocal'] as bool? ?? false,
      chapters: parsedChapters,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Audiobook && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Persisted playback resume progress for spoken-word tracks (audiobooks/podcasts).
@immutable
class PlaybackProgressEntry {
  const PlaybackProgressEntry({
    required this.mediaId,
    required this.title,
    required this.subtitle,
    required this.kind,
    required this.positionSeconds,
    required this.durationSeconds,
    required this.updatedAtMs,
    this.artworkUrl,
    this.streamUrl,
    this.albumTitle,
    this.localPath,
  });

  final String mediaId;
  final String title;
  final String subtitle;
  final SongKind kind;
  final int positionSeconds;
  final int durationSeconds;
  final int updatedAtMs;
  final String? artworkUrl;
  final String? streamUrl;
  final String? albumTitle;
  final String? localPath;

  double get progressFraction {
    if (durationSeconds <= 0) return 0.0;
    return (positionSeconds / durationSeconds).clamp(0.0, 1.0);
  }

  bool get isCompleted {
    if (durationSeconds <= 0) return false;
    if (durationSeconds >= 120 && positionSeconds >= durationSeconds - 10) {
      return true;
    }
    return positionSeconds / durationSeconds >= 0.97;
  }

  Song toSong() => Song(
    id: mediaId,
    title: title,
    artists: [ArtistRef(name: subtitle.isNotEmpty ? subtitle : 'Audio')],
    kind: kind,
    albumTitle: albumTitle,
    artworkUrl: artworkUrl,
    duration: durationSeconds > 0 ? Duration(seconds: durationSeconds) : null,
    streamUrl: streamUrl,
    localPath: localPath,
  );

  Map<String, dynamic> toJson() => {
    'mediaId': mediaId,
    'title': title,
    'subtitle': subtitle,
    'kind': kind.name,
    'positionSeconds': positionSeconds,
    'durationSeconds': durationSeconds,
    'updatedAtMs': updatedAtMs,
    'artworkUrl': artworkUrl,
    'streamUrl': streamUrl,
    'albumTitle': albumTitle,
    'localPath': localPath,
  };

  static PlaybackProgressEntry? fromJson(Map<String, dynamic> json) {
    try {
      final mediaId = (json['mediaId'] as String?)?.trim() ?? '';
      final title = (json['title'] as String?)?.trim() ?? '';
      if (mediaId.isEmpty || title.isEmpty) return null;
      final kindName = json['kind'] as String?;
      final kind = SongKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => SongKind.audiobook,
      );
      return PlaybackProgressEntry(
        mediaId: mediaId,
        title: title,
        subtitle: (json['subtitle'] as String?) ?? '',
        kind: kind,
        positionSeconds: (json['positionSeconds'] as num?)?.toInt() ?? 0,
        durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
        updatedAtMs: (json['updatedAtMs'] as num?)?.toInt() ?? 0,
        artworkUrl: json['artworkUrl'] as String?,
        streamUrl: json['streamUrl'] as String?,
        albumTitle: json['albumTitle'] as String?,
        localPath: json['localPath'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}
