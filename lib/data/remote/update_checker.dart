import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

class UpdateInfo {
  const UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.releaseUrl,
    this.apkUrl,
    this.apkAssets = const {},
    this.assets = const {},
    this.releaseNotes,
    required this.hasUpdate,
  });

  final String currentVersion;
  final String latestVersion;
  final String releaseUrl;
  final String? apkUrl;

  /// Every uploaded APK, keyed by a lowercased asset name so the installer can
  /// pick the one matching the device's CPU architecture.
  final Map<String, String> apkAssets;

  /// All uploaded release binaries (`.apk`, `.exe`, `.dmg`, `.deb`, `.AppImage`,
  /// `.ipa`, etc.) keyed by lowercased filename.
  final Map<String, String> assets;

  final String? releaseNotes;
  final bool hasUpdate;
}

/// Whether update checking is enabled.
///
/// On Desktop (Windows, macOS, Linux), update checking is enabled by default so
/// users who download setup installers or AppImages get update notifications.
/// On Android, it defaults to false to ensure strict F-Droid compliance, and is
/// enabled via --dart-define=ENABLE_UPDATES=true for direct GitHub release builds.
bool get kEnableUpdates {
  const hasEnv = bool.hasEnvironment('ENABLE_UPDATES');
  if (hasEnv) {
    return const bool.fromEnvironment('ENABLE_UPDATES');
  }
  // In debug mode or on desktop, enable updates by default.
  // F-Droid builds explicitly pass --dart-define=ENABLE_UPDATES=false.
  if (kDebugMode) return true;
  return !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);
}

class UpdateChecker {
  UpdateChecker({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;
  static const String repoUrl =
      'https://api.github.com/repos/MohammedNihadv/Euphony/releases/latest';

  /// Returns the current app version from pubspec.yaml via PackageInfo.
  /// Falls back to '0.0.0' if unavailable.
  static Future<String> getCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version; // e.g. "0.2.2"
    } catch (_) {
      return '0.0.0';
    }
  }

  /// Builds an [UpdateInfo] from a GitHub Releases API JSON payload.
  static UpdateInfo parseReleaseResponse(
    Map<String, dynamic> data, {
    required String currentVersion,
  }) {
    final rawTag = (data['tag_name'] as String? ?? '').trim();
    final latestTag = rawTag.startsWith('v') ? rawTag.substring(1) : rawTag;
    final releaseUrl =
        data['html_url'] as String? ??
        'https://github.com/MohammedNihadv/Euphony/releases';
    final releaseNotes = data['body'] as String?;

    String? apkUrl;
    final apkAssets = <String, String>{};
    final allAssets = <String, String>{};
    final rawAssets = data['assets'] as List<dynamic>?;
    if (rawAssets != null) {
      for (final asset in rawAssets) {
        if (asset is Map<String, dynamic>) {
          final name = (asset['name'] as String? ?? '').trim();
          final downloadUrl = asset['browser_download_url'] as String?;
          if (name.isEmpty || downloadUrl == null || downloadUrl.isEmpty) {
            continue;
          }
          final lower = name.toLowerCase();
          allAssets[lower] = downloadUrl;
          if (lower.endsWith('.apk')) {
            apkAssets[lower] = downloadUrl;
            apkUrl ??= downloadUrl;
          }
        }
      }
    }

    final hasUpdate = isVersionGreater(latestTag, currentVersion);

    return UpdateInfo(
      currentVersion: currentVersion,
      latestVersion: latestTag.isNotEmpty ? latestTag : currentVersion,
      releaseUrl: releaseUrl,
      apkUrl: apkUrl,
      apkAssets: apkAssets,
      assets: allAssets,
      releaseNotes: releaseNotes,
      hasUpdate: hasUpdate,
    );
  }

  Future<UpdateInfo?> checkUpdate() async {
    if (!kEnableUpdates) return null;
    try {
      final currentVersion = await getCurrentVersion();

      final response = await _dio.get<Map<String, dynamic>>(
        repoUrl,
        options: Options(headers: {'Accept': 'application/vnd.github.v3+json'}),
      );

      if (response.data == null) return null;
      return parseReleaseResponse(
        response.data!,
        currentVersion: currentVersion,
      );
    } catch (_) {
      // If offline or release not created yet, return no update
      return null;
    }
  }

  static bool isVersionGreater(String latest, String current) {
    if (latest.isEmpty) return false;
    final latestParts = latest
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();
    final currentParts = current
        .split('.')
        .map((e) => int.tryParse(e) ?? 0)
        .toList();

    for (var i = 0; i < latestParts.length || i < currentParts.length; i++) {
      final l = i < latestParts.length ? latestParts[i] : 0;
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }
}

final updateCheckerProvider = Provider<UpdateChecker>((ref) {
  return UpdateChecker();
});

final updateCheckFutureProvider = FutureProvider<UpdateInfo?>((ref) async {
  if (!kEnableUpdates) return null;
  final checker = ref.watch(updateCheckerProvider);
  return checker.checkUpdate();
});

final appVersionProvider = FutureProvider<String>((ref) async {
  return UpdateChecker.getCurrentVersion();
});
