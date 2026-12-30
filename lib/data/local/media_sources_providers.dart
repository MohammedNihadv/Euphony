import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/audio_sources.dart';
import '../../domain/song.dart';
import '../../playback/local_audio_service.dart';
import '../providers.dart';
import '../remote/audiobook_service.dart';
import '../remote/podcast_service.dart';
import '../remote/radio_browser_service.dart';
import 'media_sources_store.dart';

final mediaSourcesStoreProvider = Provider<MediaSourcesStore>(
  (ref) => MediaSourcesStore(ref.watch(sharedPreferencesProvider)),
);

final radioBrowserServiceProvider = Provider<RadioBrowserService>(
  (ref) => RadioBrowserService(),
);

final podcastServiceProvider = Provider<PodcastService>(
  (ref) => PodcastService(),
);

final audiobookServiceProvider = Provider<AudiobookService>(
  (ref) => AudiobookService(podcastService: ref.watch(podcastServiceProvider)),
);

final localAudioServiceProvider = Provider<LocalAudioService>(
  (ref) => LocalAudioService(),
);

// ── Favorite Radio Stations ─────────────────────────────────────────────────

class FavoriteRadioStationsNotifier extends Notifier<List<RadioStation>> {
  @override
  List<RadioStation> build() =>
      ref.watch(mediaSourcesStoreProvider).readFavoriteStations();

  Future<void> toggle(RadioStation station) async {
    final store = ref.read(mediaSourcesStoreProvider);
    final exists = state.any((s) => s.stationUuid == station.stationUuid);
    final next = exists
        ? state.where((s) => s.stationUuid != station.stationUuid).toList()
        : [station, ...state];
    state = next;
    await store.writeFavoriteStations(next);
  }

  bool isFavorite(String stationUuid) =>
      state.any((s) => s.stationUuid == stationUuid);
}

final favoriteRadioStationsProvider =
    NotifierProvider<FavoriteRadioStationsNotifier, List<RadioStation>>(
      FavoriteRadioStationsNotifier.new,
    );

// ── Subscribed Podcasts ─────────────────────────────────────────────────────

class SubscribedPodcastsNotifier extends Notifier<List<PodcastShow>> {
  @override
  List<PodcastShow> build() =>
      ref.watch(mediaSourcesStoreProvider).readSubscribedPodcasts();

  Future<void> toggle(PodcastShow show) async {
    final store = ref.read(mediaSourcesStoreProvider);
    final exists = state.any((s) => s.feedUrl == show.feedUrl);
    final next = exists
        ? state.where((s) => s.feedUrl != show.feedUrl).toList()
        : [show, ...state];
    state = next;
    await store.writeSubscribedPodcasts(next);
  }

  Future<void> subscribe(PodcastShow show) async {
    if (state.any((s) => s.feedUrl == show.feedUrl)) return;
    final store = ref.read(mediaSourcesStoreProvider);
    final next = [show, ...state];
    state = next;
    await store.writeSubscribedPodcasts(next);
  }

  bool isSubscribed(String feedUrl) => state.any((s) => s.feedUrl == feedUrl);
}

final subscribedPodcastsProvider =
    NotifierProvider<SubscribedPodcastsNotifier, List<PodcastShow>>(
      SubscribedPodcastsNotifier.new,
    );

// ── Saved & Local Audiobooks ────────────────────────────────────────────────

class SavedAudiobooksNotifier extends Notifier<List<Audiobook>> {
  @override
  List<Audiobook> build() =>
      ref.watch(mediaSourcesStoreProvider).readSavedAudiobooks();

  Future<void> toggleSave(Audiobook book) async {
    final store = ref.read(mediaSourcesStoreProvider);
    final exists = state.any((b) => b.id == book.id);
    final next = exists
        ? state.where((b) => b.id != book.id).toList()
        : [book, ...state];
    state = next;
    await store.writeSavedAudiobooks(next);
  }

  Future<void> addOrUpdate(Audiobook book) async {
    final store = ref.read(mediaSourcesStoreProvider);
    final next = [book, ...state.where((b) => b.id != book.id)];
    state = next;
    await store.writeSavedAudiobooks(next);
  }

  Future<void> remove(String bookId) async {
    final store = ref.read(mediaSourcesStoreProvider);
    final next = state.where((b) => b.id != bookId).toList();
    state = next;
    await store.writeSavedAudiobooks(next);
  }
}

final savedAudiobooksProvider =
    NotifierProvider<SavedAudiobooksNotifier, List<Audiobook>>(
      SavedAudiobooksNotifier.new,
    );

// ── Local Music Library ─────────────────────────────────────────────────────

class LocalTracksNotifier extends Notifier<List<Song>> {
  @override
  List<Song> build() => ref.watch(mediaSourcesStoreProvider).readLocalTracks();

  Future<int> addFilePaths(List<String> paths) async {
    final service = ref.read(localAudioServiceProvider);
    final incoming = service.songsFromFilePaths(paths);
    return _mergeTracks(incoming);
  }

  Future<int> scanFolder(String folderPath) async {
    final store = ref.read(mediaSourcesStoreProvider);
    final folders = store.readLocalFolders();
    if (!folders.contains(folderPath)) {
      await store.writeLocalFolders([...folders, folderPath]);
    }
    final service = ref.read(localAudioServiceProvider);
    final incoming = await service.scanDirectory(folderPath);
    return _mergeTracks(incoming);
  }

  Future<int> rescanAllFolders() async {
    final store = ref.read(mediaSourcesStoreProvider);
    final service = ref.read(localAudioServiceProvider);
    final folders = store.readLocalFolders();
    var added = 0;
    for (final folder in folders) {
      final incoming = await service.scanDirectory(folder);
      added += await _mergeTracks(incoming);
    }
    return added;
  }

  Future<void> removeTrack(String trackId) async {
    final store = ref.read(mediaSourcesStoreProvider);
    final next = state.where((t) => t.id != trackId).toList();
    state = next;
    await store.writeLocalTracks(next);
  }

  Future<void> clearAll() async {
    final store = ref.read(mediaSourcesStoreProvider);
    state = const [];
    await store.writeLocalTracks(const []);
    await store.writeLocalFolders(const []);
  }

  Future<int> _mergeTracks(List<Song> incoming) async {
    if (incoming.isEmpty) return 0;
    final store = ref.read(mediaSourcesStoreProvider);
    final existingIds = state.map((s) => s.id).toSet();
    final uniqueNew = incoming
        .where((s) => !existingIds.contains(s.id))
        .toList();
    if (uniqueNew.isEmpty) return 0;
    final next = [...state, ...uniqueNew];
    state = next;
    await store.writeLocalTracks(next);
    return uniqueNew.length;
  }
}

final localTracksProvider = NotifierProvider<LocalTracksNotifier, List<Song>>(
  LocalTracksNotifier.new,
);

// ── Playback Resume Progress (Audiobooks & Podcasts) ────────────────────────

class PlaybackProgressNotifier
    extends Notifier<Map<String, PlaybackProgressEntry>> {
  @override
  Map<String, PlaybackProgressEntry> build() =>
      ref.watch(mediaSourcesStoreProvider).readProgressMap();

  Future<void> record({
    required Song song,
    required Duration position,
    Duration? totalDuration,
  }) async {
    final store = ref.read(mediaSourcesStoreProvider);
    await store.saveProgress(
      song: song,
      position: position,
      totalDuration: totalDuration,
    );
    state = store.readProgressMap();
  }

  Future<void> clearEntry(String mediaId) async {
    final store = ref.read(mediaSourcesStoreProvider);
    await store.removeProgress(mediaId);
    state = store.readProgressMap();
  }
}

final playbackProgressProvider =
    NotifierProvider<
      PlaybackProgressNotifier,
      Map<String, PlaybackProgressEntry>
    >(PlaybackProgressNotifier.new);
