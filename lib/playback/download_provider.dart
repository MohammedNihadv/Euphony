import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../core/log.dart';
import '../data/providers.dart';
import '../domain/song.dart';
import '../playback/player_provider.dart';

final _log = logFor('download');

const _downloadedSongsKey = 'offline_downloaded_songs_v1';

// ---------------------------------------------------------------------------
// Download progress
// ---------------------------------------------------------------------------

class DownloadProgressNotifier extends Notifier<Map<String, double>> {
  @override
  Map<String, double> build() => const {};

  void setProgress(String songId, double progress) {
    state = {...state, songId: progress.clamp(0.0, 1.0)};
  }

  void removeProgress(String songId) {
    final next = {...state}..remove(songId);
    state = next;
  }
}

final downloadProgressProvider =
    NotifierProvider<DownloadProgressNotifier, Map<String, double>>(
      DownloadProgressNotifier.new,
    );

// ---------------------------------------------------------------------------
// Downloaded songs list
// ---------------------------------------------------------------------------

class DownloadedSongsNotifier extends Notifier<List<Song>> {
  @override
  List<Song> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    try {
      final jsonStr = prefs.getString(_downloadedSongsKey);
      if (jsonStr != null && jsonStr.isNotEmpty) {
        final list = json.decode(jsonStr) as List<dynamic>;
        return list
            .map((item) => _songFromJson(item as Map<String, dynamic>))
            .whereType<Song>()
            .toList();
      }
    } catch (e) {
      _log.warning('Failed to load downloaded songs: $e');
    }
    return const [];
  }

  Future<void> _saveToPrefs(List<Song> songs) async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setString(
        _downloadedSongsKey,
        json.encode(songs.map(_songToJson).toList()),
      );
    } catch (e) {
      _log.warning('Failed to save downloaded songs: $e');
    }
  }

  bool isDownloaded(String songId) => state.any((s) => s.id == songId);

  Future<String?> getLocalFilePath(String songId) async {
    if (!isDownloaded(songId)) return null;
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final file = File('${docDir.path}/offline_audio/$songId.audio');
      if (file.existsSync()) return file.path;
    } catch (e) {
      _log.warning('Error checking local audio file for $songId: $e');
    }
    return null;
  }

  /// Downloads [song] using the **InnerTube** player endpoint — the same
  /// pipeline that drives playback, proven reliable on Android.
  ///
  /// Flow:
  ///  1. Ask InnerTube for streaming data (tries 4 clients, retries on error).
  ///  2. Pick the best audio-only URL with [pickAudioStreamUrl].
  ///  3. Download via Dio with progress callbacks, saving as a temp file first.
  ///  4. Atomically rename to the final path on success.
  Future<void> downloadSong(Song song) async {
    if (isDownloaded(song.id) || song.isLive || song.isLocalFile) return;

    final progressNotifier = ref.read(downloadProgressProvider.notifier);
    progressNotifier.setProgress(song.id, 0.01);

    try {
      // ── 2. Prepare output paths ────────────────────────────────────────
      final docDir = await getApplicationDocumentsDirectory();
      final dir = Directory('${docDir.path}/offline_audio');
      if (!dir.existsSync()) dir.createSync(recursive: true);

      final filePath = '${dir.path}/${song.id}.audio';
      final tempPath = '${dir.path}/${song.id}.tmp';
      final tempFile = File(tempPath);
      if (tempFile.existsSync()) tempFile.deleteSync();

      // ── Direct URL download for Podcasts & Audiobooks ──────────────────
      final directUrl = song.streamUrl?.trim();
      if (directUrl != null &&
          (directUrl.startsWith('http://') ||
              directUrl.startsWith('https://'))) {
        _log.info('Downloading "${song.title}" directly from $directUrl...');
        final dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(minutes: 10),
            headers: const {
              'User-Agent':
                  'Euphony/1.0 (+https://github.com/MohammedNihadv/Euphony)',
            },
          ),
        );
        await dio.download(
          directUrl,
          tempPath,
          onReceiveProgress: (received, total) {
            if (total > 0) {
              progressNotifier.setProgress(
                song.id,
                (received / total).clamp(0.01, 0.99),
              );
            }
          },
        );
        dio.close();
        if (tempFile.existsSync()) {
          tempFile.renameSync(filePath);
        } else {
          throw Exception('Temp file missing after direct download');
        }
        progressNotifier.setProgress(song.id, 1.0);
        final next = [song, ...state.where((s) => s.id != song.id)];
        state = next;
        await _saveToPrefs(next);
        _log.info('Downloaded "${song.title}" -> $filePath');
        return;
      }

      // ── 1. Resolve stream URL ───────────────────────────────────────────
      String? streamUrl;

      final client = ref.read(innertubeClientProvider);
      try {
        final result = await client
            .player(song.id)
            .timeout(const Duration(seconds: 15));
        result.fold(
          (data) {
            final streamingData =
                data['streamingData'] as Map<String, dynamic>?;
            if (streamingData != null) {
              streamUrl = pickAudioStreamUrl(streamingData, quality: 'HIGH');
            }
          },
          (failure) {
            _log.warning('InnerTube player failed for ${song.id}: $failure');
          },
        );

        // Secondary fallback: YoutubeExplode with active non-capped profiles
        if (streamUrl?.isEmpty ?? true) {
          streamUrl = await resolveStreamUrlWithYoutubeExplode(
            song.id,
            profiles: client.activePlayerClients,
          );
        }
      } catch (e) {
        _log.warning('InnerTube download resolve threw for ${song.id}: $e');
        if (streamUrl?.isEmpty ?? true) {
          streamUrl = await resolveStreamUrlWithYoutubeExplode(song.id);
        }
      }

      final resolvedUrl = streamUrl;
      if (resolvedUrl == null || resolvedUrl.isEmpty) {
        throw Exception('No playable audio stream found for ${song.id}');
      }

      _log.info('Downloading "${song.title}" via chunked relay...');
      await _downloadUrlInChunks(
        streamUrl: resolvedUrl,
        outputFile: tempFile,
        songId: song.id,
        progressNotifier: progressNotifier,
        userAgent: client.userAgentForStreamUrl(resolvedUrl),
      );

      // ── 3. Atomic rename ───────────────────────────────────────────────
      if (tempFile.existsSync()) {
        tempFile.renameSync(filePath);
      } else {
        throw Exception('Temp file missing after download');
      }

      // ── 5. Mark as downloaded ──────────────────────────────────────────
      progressNotifier.setProgress(song.id, 1.0);
      final next = [song, ...state.where((s) => s.id != song.id)];
      state = next;
      await _saveToPrefs(next);
      _log.info('Downloaded "${song.title}" → $filePath');
    } catch (e, st) {
      _log.warning('Download failed for ${song.id}: $e\n$st');
      // Clean up any partial temp file
      try {
        final docDir = await getApplicationDocumentsDirectory();
        final temp = File('${docDir.path}/offline_audio/${song.id}.tmp');
        if (temp.existsSync()) temp.deleteSync();
      } catch (_) {}
    } finally {
      Future.delayed(const Duration(seconds: 2), () {
        progressNotifier.removeProgress(song.id);
      });
    }
  }

  Future<void> removeDownload(String songId) async {
    try {
      final docDir = await getApplicationDocumentsDirectory();
      final file = File('${docDir.path}/offline_audio/$songId.audio');
      if (file.existsSync()) file.deleteSync();
      final next = state.where((s) => s.id != songId).toList();
      state = next;
      await _saveToPrefs(next);
    } catch (e) {
      _log.warning('Error removing download $songId: $e');
    }
  }

  Future<void> _downloadUrlInChunks({
    required String streamUrl,
    required File outputFile,
    required String songId,
    required DownloadProgressNotifier progressNotifier,
    String? userAgent,
  }) async {
    final uri = Uri.parse(streamUrl);
    int totalBytes = int.tryParse(uri.queryParameters['clen'] ?? '') ?? 0;

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20)
      ..autoUncompress = false
      ..idleTimeout = const Duration(seconds: 30);

    const fallbackUserAgent =
        'com.google.android.youtube/19.09.37 (Linux; U; Android 11) gzip';
    var activeUserAgent = (userAgent != null && userAgent.isNotEmpty)
        ? userAgent
        : fallbackUserAgent;

    final output = outputFile.openWrite();
    var start = 0;
    const chunkSize = 512 * 1024;

    try {
      while (true) {
        var end = start + chunkSize - 1;
        if (totalBytes > 0 && end > totalBytes - 1) {
          end = totalBytes - 1;
        }

        Future<HttpClientResponse> sendChunk(String ua) async {
          final req = await client.getUrl(uri);
          req.headers.set(HttpHeaders.rangeHeader, 'bytes=$start-$end');
          req.headers.set(HttpHeaders.userAgentHeader, ua);
          return req.close();
        }

        var res = await sendChunk(activeUserAgent);
        if (res.statusCode == HttpStatus.forbidden &&
            activeUserAgent != fallbackUserAgent) {
          await res.drain<void>();
          activeUserAgent = fallbackUserAgent;
          res = await sendChunk(activeUserAgent);
        }
        if (res.statusCode != HttpStatus.ok &&
            res.statusCode != HttpStatus.partialContent) {
          if (start > 0 &&
              (res.statusCode == HttpStatus.requestedRangeNotSatisfiable ||
                  res.statusCode == 416)) {
            break;
          }
          throw HttpException('HTTP ${res.statusCode}: ${res.reasonPhrase}');
        }

        if (totalBytes == 0) {
          final cr = res.headers.value(HttpHeaders.contentRangeHeader);
          if (cr != null) {
            final match = RegExp(r'/(\d+)').firstMatch(cr);
            if (match != null) {
              totalBytes = int.tryParse(match.group(1)!) ?? 0;
            }
          }
        }

        var chunkBytes = 0;
        await for (final data in res) {
          output.add(data);
          chunkBytes += data.length;
        }

        if (chunkBytes == 0) break;
        start += chunkBytes;

        if (totalBytes > 0) {
          final pct = (start / totalBytes).clamp(0.01, 0.99);
          progressNotifier.setProgress(songId, pct);
          if (start >= totalBytes) break;
        }
      }
    } finally {
      await output.flush();
      await output.close();
      client.close();
    }
  }

  // ── JSON serialization ──────────────────────────────────────────────────

  Map<String, dynamic> _songToJson(Song s) => s.toJson();

  Song? _songFromJson(Map<String, dynamic> json) => Song.fromJson(json);
}

final downloadedSongsProvider =
    NotifierProvider<DownloadedSongsNotifier, List<Song>>(
      DownloadedSongsNotifier.new,
    );
