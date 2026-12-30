import 'dart:io';

import 'package:flutter/foundation.dart';

import '../domain/artist_ref.dart';
import '../domain/audio_sources.dart';
import '../domain/song.dart';

/// Resolves and scans device-local audio files for both Music and Audiobooks
/// without requiring invasive broad storage permissions (compatible with SAF).
class LocalAudioService {
  static const supportedExtensions = <String>{
    '.mp3',
    '.m4a',
    '.m4b',
    '.flac',
    '.ogg',
    '.opus',
    '.wav',
    '.aac',
    '.wma',
  };

  static bool isSupportedAudioFile(String filePath) {
    final dot = filePath.lastIndexOf('.');
    if (dot < 0 || dot == filePath.length - 1) return false;
    return supportedExtensions.contains(filePath.substring(dot).toLowerCase());
  }

  /// Recursively scans [directoryPath] for supported audio files.
  Future<List<Song>> scanDirectory(
    String directoryPath, {
    bool forceAudiobook = false,
    int maxFiles = 1500,
  }) async {
    if (kIsWeb) return const [];
    final dir = Directory(directoryPath);
    if (!dir.existsSync()) return const [];

    final files = <String>[];
    try {
      await for (final entity in dir.list(
        recursive: true,
        followLinks: false,
      )) {
        if (entity is File && isSupportedAudioFile(entity.path)) {
          files.add(entity.path);
          if (files.length >= maxFiles) break;
        }
      }
    } catch (_) {
      // Ignore unreadable system subfolders gracefully.
    }

    files.sort(naturalComparePaths);
    return [
      for (var i = 0; i < files.length; i++)
        songFromFilePath(
          files[i],
          forceAudiobook: forceAudiobook,
          trackNumber: i + 1,
        ),
    ];
  }

  /// Converts picked local audio paths into normalized [Song] items.
  List<Song> songsFromFilePaths(
    Iterable<String> paths, {
    bool forceAudiobook = false,
  }) {
    final valid = paths.where(isSupportedAudioFile).toList()
      ..sort(naturalComparePaths);
    return [
      for (var i = 0; i < valid.length; i++)
        songFromFilePath(
          valid[i],
          forceAudiobook: forceAudiobook,
          trackNumber: i + 1,
        ),
    ];
  }

  /// Converts a single local filesystem path into a playable [Song].
  static Song songFromFilePath(
    String filePath, {
    bool forceAudiobook = false,
    int? trackNumber,
  }) {
    final lower = filePath.toLowerCase();
    final isAudiobook = forceAudiobook || lower.endsWith('.m4b');
    final fileName = _basenameWithoutExtension(filePath);
    final parentName = _parentFolderName(filePath);
    final parsed = parseArtistAndTitle(fileName);

    final idPrefix = isAudiobook ? 'audiobook_local_' : 'local_';
    return Song(
      id: '$idPrefix${fnv1aHex(filePath)}',
      title: parsed.title,
      artists: [
        ArtistRef(
          name:
              parsed.artist ??
              (parentName.isNotEmpty
                  ? parentName
                  : (isAudiobook ? 'Local Audiobook' : 'Local File')),
        ),
      ],
      kind: isAudiobook ? SongKind.audiobook : SongKind.song,
      albumTitle: parentName.isNotEmpty
          ? parentName
          : (isAudiobook ? 'Local Audiobooks' : 'Local Music'),
      trackNumber: trackNumber,
      streamUrl: File(filePath).uri.toString(),
      localPath: filePath,
    );
  }

  /// Groups local audio files into a multi-chapter local [Audiobook].
  static Audiobook audiobookFromFiles({
    required String title,
    required List<String> filePaths,
    String author = 'Local Audiobook',
  }) {
    final sorted = filePaths.where(isSupportedAudioFile).toList()
      ..sort(naturalComparePaths);
    final bookId = 'local_book_${fnv1aHex(title + (sorted.firstOrNull ?? ''))}';
    final chapters = <AudiobookChapter>[
      for (var i = 0; i < sorted.length; i++)
        AudiobookChapter(
          id: 'ch_${i + 1}_${fnv1aHex(sorted[i])}',
          bookId: bookId,
          bookTitle: title,
          title: parseArtistAndTitle(
            _basenameWithoutExtension(sorted[i]),
          ).title,
          audioUrl: File(sorted[i]).uri.toString(),
          author: author,
          trackNumber: i + 1,
          localPath: sorted[i],
        ),
    ];

    return Audiobook(
      id: bookId,
      title: title,
      author: author,
      isLocal: true,
      chapters: chapters,
    );
  }

  /// Parses `"01 - Artist - Song Title"` or `"Artist - Title"` filenames cleanly.
  static ({String? artist, String title}) parseArtistAndTitle(String rawName) {
    var clean = rawName
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    // Strip leading numeric track numbers like "01. ", "01 - ", "1 - ".
    clean = clean.replaceFirst(RegExp(r'^\d{1,3}[\s._-]+'), '').trim();
    final parts = clean.split(' - ');
    if (parts.length >= 2) {
      final artist = parts.first.trim();
      final title = parts.sublist(1).join(' - ').trim();
      if (artist.isNotEmpty && title.isNotEmpty) {
        return (artist: artist, title: title);
      }
    }
    return (artist: null, title: clean.isEmpty ? rawName : clean);
  }

  static int naturalComparePaths(String a, String b) {
    final nameA = _basenameWithoutExtension(a).toLowerCase();
    final nameB = _basenameWithoutExtension(b).toLowerCase();
    final tokenPattern = RegExp(r'(\d+|\D+)');
    final tokensA = tokenPattern
        .allMatches(nameA)
        .map((m) => m.group(0)!)
        .toList();
    final tokensB = tokenPattern
        .allMatches(nameB)
        .map((m) => m.group(0)!)
        .toList();

    final minLen = tokensA.length < tokensB.length
        ? tokensA.length
        : tokensB.length;
    for (var i = 0; i < minLen; i++) {
      final ta = tokensA[i];
      final tb = tokensB[i];
      final na = int.tryParse(ta);
      final nb = int.tryParse(tb);
      if (na != null && nb != null) {
        if (na != nb) return na.compareTo(nb);
      } else {
        final cmp = ta.compareTo(tb);
        if (cmp != 0) return cmp;
      }
    }
    return tokensA.length.compareTo(tokensB.length);
  }

  static String _basenameWithoutExtension(String path) {
    final normalized = path.replaceAll('\\', '/');
    final slash = normalized.lastIndexOf('/');
    final fileName = slash >= 0 ? normalized.substring(slash + 1) : normalized;
    final dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }

  static String _parentFolderName(String path) {
    final normalized = path.replaceAll('\\', '/');
    final segments = normalized
        .split('/')
        .where((s) => s.trim().isNotEmpty)
        .toList();
    if (segments.length < 2) return '';
    return segments[segments.length - 2];
  }
}
