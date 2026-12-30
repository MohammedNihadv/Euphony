import 'package:meta/meta.dart';

import '../core/util/thumbnail_url.dart';
import 'artist_ref.dart';

/// What kind of thing a "song" actually is.
///
/// YouTube Music mixes real audio tracks with music videos and user uploads in
/// the same shelves. They behave differently — videos are larger, often have a
/// different duration than the audio release, and some cannot be cached — so
/// the distinction is kept rather than flattened.
enum SongKind { song, video, upload, episode, radio, audiobook }

/// A playable track.
@immutable
class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artists,
    this.kind = SongKind.song,
    this.albumId,
    this.albumTitle,
    this.artworkUrl,
    this.duration,
    this.year,
    this.trackNumber,
    this.isExplicit = false,
    this.playlistId,
    this.streamUrl,
    this.isLive = false,
    this.localPath,
    this.feedUrl,
  });

  /// Primary key everywhere in Euphony (YouTube id or prefixed source id).
  final String id;
  final String title;
  final List<ArtistRef> artists;
  final SongKind kind;
  final String? albumId;
  final String? albumTitle;
  final String? artworkUrl;
  final Duration? duration;
  final int? year;
  final int? trackNumber;
  final bool isExplicit;

  /// The playlist this song was found in, when it came from one — needed to
  /// start radio from the right context.
  final String? playlistId;

  /// Direct audio stream URL (radio stream, podcast enclosure, audiobook URL,
  /// or local `file://` URI) used when playback bypasses InnerTube.
  final String? streamUrl;

  /// Whether this track is an unbounded live broadcast stream (e.g. Radio).
  final bool isLive;

  /// Original filesystem path for local music files or local audiobooks.
  final String? localPath;

  /// Optional feed/homepage URL associated with podcasts or radio stations.
  final String? feedUrl;

  String get artistNames => formatArtists(artists);

  bool get isSpokenWord =>
      kind == SongKind.episode || kind == SongKind.audiobook;

  bool get isLocalFile => localPath != null && localPath!.isNotEmpty;

  ThumbnailUrl? get artwork =>
      artworkUrl == null ? null : ThumbnailUrl(artworkUrl!);

  Song copyWith({
    String? title,
    List<ArtistRef>? artists,
    SongKind? kind,
    String? albumId,
    String? albumTitle,
    String? artworkUrl,
    Duration? duration,
    int? year,
    int? trackNumber,
    bool? isExplicit,
    String? playlistId,
    String? streamUrl,
    bool? isLive,
    String? localPath,
    String? feedUrl,
  }) => Song(
    id: id,
    title: title ?? this.title,
    artists: artists ?? this.artists,
    kind: kind ?? this.kind,
    albumId: albumId ?? this.albumId,
    albumTitle: albumTitle ?? this.albumTitle,
    artworkUrl: artworkUrl ?? this.artworkUrl,
    duration: duration ?? this.duration,
    year: year ?? this.year,
    trackNumber: trackNumber ?? this.trackNumber,
    isExplicit: isExplicit ?? this.isExplicit,
    playlistId: playlistId ?? this.playlistId,
    streamUrl: streamUrl ?? this.streamUrl,
    isLive: isLive ?? this.isLive,
    localPath: localPath ?? this.localPath,
    feedUrl: feedUrl ?? this.feedUrl,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'artists': artists.map((a) => {'id': a.browseId, 'name': a.name}).toList(),
    'kind': kind.name,
    'albumId': albumId,
    'albumTitle': albumTitle,
    'artworkUrl': artworkUrl,
    'duration': duration?.inSeconds,
    'year': year,
    'trackNumber': trackNumber,
    'isExplicit': isExplicit,
    'playlistId': playlistId,
    'streamUrl': streamUrl,
    'isLive': isLive,
    'localPath': localPath,
    'feedUrl': feedUrl,
  };

  static Song? fromJson(Map<String, dynamic> json) {
    try {
      final id = json['id'] as String?;
      if (id == null || id.isEmpty) return null;
      final artistsList =
          (json['artists'] as List<dynamic>?)?.map((item) {
            final m = item as Map<String, dynamic>;
            return ArtistRef(
              browseId: m['id'] as String?,
              name: m['name'] as String? ?? 'Unknown',
            );
          }).toList() ??
          const [];
      final kindName = json['kind'] as String?;
      final kind = SongKind.values.firstWhere(
        (k) => k.name == kindName,
        orElse: () => SongKind.song,
      );
      final durationSec = (json['duration'] as num?)?.toInt();
      return Song(
        id: id,
        title: json['title'] as String? ?? 'Unknown',
        artists: artistsList,
        kind: kind,
        albumId: json['albumId'] as String?,
        albumTitle: json['albumTitle'] as String?,
        artworkUrl: json['artworkUrl'] as String?,
        duration: durationSec != null ? Duration(seconds: durationSec) : null,
        year: (json['year'] as num?)?.toInt(),
        trackNumber: (json['trackNumber'] as num?)?.toInt(),
        isExplicit: json['isExplicit'] as bool? ?? false,
        playlistId: json['playlistId'] as String?,
        streamUrl: json['streamUrl'] as String?,
        isLive: json['isLive'] as bool? ?? false,
        localPath: json['localPath'] as String?,
        feedUrl: json['feedUrl'] as String?,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  String toString() => 'Song($id, "$title", $artistNames)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Song && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
