import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/audio_sources.dart';
import '../../domain/song.dart';

/// Persists multi-source library collections and spoken-word resume progress
/// locally using [SharedPreferences].
class MediaSourcesStore {
  MediaSourcesStore(this._prefs);

  static const _favoriteStationsKey = 'euphony_favorite_radio_stations_v1';
  static const _subscribedPodcastsKey = 'euphony_subscribed_podcasts_v1';
  static const _savedAudiobooksKey = 'euphony_saved_audiobooks_v1';
  static const _localTracksKey = 'euphony_local_audio_tracks_v1';
  static const _localFoldersKey = 'euphony_local_audio_folders_v1';
  static const _resumeProgressKey = 'euphony_spoken_resume_progress_v1';

  final SharedPreferences _prefs;

  // ── Radio Browser favorites ───────────────────────────────────────────────

  List<RadioStation> readFavoriteStations() {
    return _readList(_favoriteStationsKey, (m) => RadioStation.fromJson(m));
  }

  Future<void> writeFavoriteStations(List<RadioStation> stations) async {
    await _writeList(
      _favoriteStationsKey,
      stations.map((s) => s.toJson()).toList(),
    );
  }

  // ── Subscribed Podcasts ───────────────────────────────────────────────────

  List<PodcastShow> readSubscribedPodcasts() {
    return _readList(_subscribedPodcastsKey, (m) => PodcastShow.fromJson(m));
  }

  Future<void> writeSubscribedPodcasts(List<PodcastShow> shows) async {
    await _writeList(
      _subscribedPodcastsKey,
      shows.map((s) => s.toJson()).toList(),
    );
  }

  // ── Saved / Local Audiobooks ──────────────────────────────────────────────

  List<Audiobook> readSavedAudiobooks() {
    return _readList(_savedAudiobooksKey, (m) => Audiobook.fromJson(m));
  }

  Future<void> writeSavedAudiobooks(List<Audiobook> books) async {
    await _writeList(
      _savedAudiobooksKey,
      books.map((b) => b.toJson()).toList(),
    );
  }

  // ── Local Music Tracks & Watched Folders ──────────────────────────────────

  List<Song> readLocalTracks() {
    return _readList(_localTracksKey, (m) => Song.fromJson(m));
  }

  Future<void> writeLocalTracks(List<Song> tracks) async {
    await _writeList(_localTracksKey, tracks.map((t) => t.toJson()).toList());
  }

  List<String> readLocalFolders() {
    return _prefs.getStringList(_localFoldersKey) ?? const [];
  }

  Future<void> writeLocalFolders(List<String> folders) async {
    await _prefs.setStringList(_localFoldersKey, folders);
  }

  // ── Resume Positions (Podcasts & Audiobooks) ──────────────────────────────

  Map<String, PlaybackProgressEntry> readProgressMap() {
    try {
      final raw = _prefs.getString(_resumeProgressKey);
      if (raw == null || raw.isEmpty) return const {};
      final decoded = json.decode(raw);
      if (decoded is! Map<String, dynamic>) return const {};
      final out = <String, PlaybackProgressEntry>{};
      for (final entry in decoded.entries) {
        final value = entry.value;
        if (value is Map<String, dynamic>) {
          final parsed = PlaybackProgressEntry.fromJson(value);
          if (parsed != null) {
            out[entry.key] = parsed;
          }
        }
      }
      return out;
    } catch (_) {
      return const {};
    }
  }

  Duration? readResumePosition(String mediaId) {
    final entry = readProgressMap()[mediaId];
    if (entry == null || entry.isCompleted || entry.positionSeconds < 5) {
      return null;
    }
    return Duration(seconds: entry.positionSeconds);
  }

  Future<void> saveProgress({
    required Song song,
    required Duration position,
    Duration? totalDuration,
  }) async {
    if (!song.isSpokenWord) return;
    final current = Map<String, PlaybackProgressEntry>.from(readProgressMap());
    final posSec = position.inSeconds;
    final durSec = totalDuration?.inSeconds ?? song.duration?.inSeconds ?? 0;

    if (posSec < 3 && !current.containsKey(song.id)) return;

    final entry = PlaybackProgressEntry(
      mediaId: song.id,
      title: song.title,
      subtitle: song.artistNames,
      kind: song.kind,
      positionSeconds: posSec,
      durationSeconds: durSec,
      updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      artworkUrl: song.artworkUrl,
      streamUrl: song.streamUrl,
      albumTitle: song.albumTitle,
      localPath: song.localPath,
    );

    if (entry.isCompleted) {
      current.remove(song.id);
    } else {
      current[song.id] = entry;
    }

    // Cap stored progress history to most recent 100 entries.
    if (current.length > 100) {
      final sorted = current.entries.toList()
        ..sort((a, b) => b.value.updatedAtMs.compareTo(a.value.updatedAtMs));
      final trimmed = Map<String, PlaybackProgressEntry>.fromEntries(
        sorted.take(100),
      );
      await _prefs.setString(
        _resumeProgressKey,
        json.encode(trimmed.map((k, v) => MapEntry(k, v.toJson()))),
      );
      return;
    }

    await _prefs.setString(
      _resumeProgressKey,
      json.encode(current.map((k, v) => MapEntry(k, v.toJson()))),
    );
  }

  Future<void> removeProgress(String mediaId) async {
    final current = Map<String, PlaybackProgressEntry>.from(readProgressMap());
    if (current.remove(mediaId) != null) {
      await _prefs.setString(
        _resumeProgressKey,
        json.encode(current.map((k, v) => MapEntry(k, v.toJson()))),
      );
    }
  }

  // ── Internal helpers ──────────────────────────────────────────────────────

  List<T> _readList<T>(String key, T? Function(Map<String, dynamic>) parser) {
    try {
      final raw = _prefs.getString(key);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = json.decode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(parser)
          .whereType<T>()
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> items) async {
    await _prefs.setString(key, json.encode(items));
  }
}
