import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'update_checker.dart';

/// Resolved release binary matched to the user's current OS and architecture.
@immutable
class PlatformUpdateAsset {
  const PlatformUpdateAsset({
    required this.url,
    required this.fileName,
    required this.isDirectInstallable,
  });

  final String url;
  final String fileName;

  /// True on platforms where Euphony can download the binary in-app and
  /// hand it straight to the OS installer (Android, Windows, macOS, Linux).
  final bool isDirectInstallable;
}

class AppUpdater {
  AppUpdater({Dio? dio}) : _dio = dio ?? Dio();

  final Dio _dio;

  /// Picks the release APK matching this device's CPU architecture.
  /// Prefers standard direct-install builds over F-Droid binaries.
  static Future<String?> pickApkUrl(
    UpdateInfo info, {
    List<String>? abisOverride,
  }) async {
    if (info.apkAssets.isEmpty) return info.apkUrl;

    // Filter to standard direct-install APKs (excluding F-Droid builds)
    final directAssets = Map<String, String>.fromEntries(
      info.apkAssets.entries.where((e) => !e.key.contains('fdroid')),
    );
    final assetsToSearch =
        directAssets.isNotEmpty ? directAssets : info.apkAssets;

    var abis = abisOverride ?? <String>[];
    if (abisOverride == null && !kIsWeb && Platform.isAndroid) {
      try {
        final android = await DeviceInfoPlugin().androidInfo;
        abis = android.supportedAbis.map((a) => a.toLowerCase()).toList();
      } catch (_) {}
    }

    String? match(String token) {
      for (final entry in assetsToSearch.entries) {
        if (entry.key.contains(token)) return entry.value;
      }
      return null;
    }

    for (final rawAbi in abis) {
      final abi = rawAbi.toLowerCase();
      if (abi.contains('arm64')) {
        final u = match('arm64');
        if (u != null) return u;
      } else if (abi.contains('armeabi') || abi.contains('v7a')) {
        final u = match('armeabi') ?? match('v7a');
        if (u != null) return u;
      } else if (abi.contains('x86_64')) {
        final u = match('x86_64');
        if (u != null) return u;
      } else if (abi.contains('x86')) {
        final u = match('x86');
        if (u != null) return u;
      }
    }

    return match('arm64') ?? assetsToSearch.values.first;
  }

  /// Picks the appropriate installer or binary asset for the current OS.
  static Future<PlatformUpdateAsset?> pickDownloadForCurrentPlatform(
    UpdateInfo info, {
    TargetPlatform? platformOverride,
    List<String>? androidAbisOverride,
    bool? isDebianLinuxOverride,
  }) async {
    if (kIsWeb && platformOverride == null) return null;
    final platform = platformOverride ?? defaultTargetPlatform;

    MapEntry<String, String>? findAsset(bool Function(String name) predicate) {
      for (final entry in info.assets.entries) {
        if (predicate(entry.key)) return entry;
      }
      return null;
    }

    switch (platform) {
      case TargetPlatform.android:
        final apkUrl = await pickApkUrl(
          info,
          abisOverride: androidAbisOverride,
        );
        if (apkUrl == null) return null;
        return PlatformUpdateAsset(
          url: apkUrl,
          fileName: 'euphony-update.apk',
          isDirectInstallable: true,
        );

      case TargetPlatform.windows:
        final exe =
            findAsset((n) => n.endsWith('.exe')) ??
            findAsset((n) => n.contains('windows') && n.endsWith('.zip'));
        if (exe == null) return null;
        return PlatformUpdateAsset(
          url: exe.value,
          fileName: exe.key,
          isDirectInstallable: exe.key.endsWith('.exe'),
        );

      case TargetPlatform.macOS:
        final dmg = findAsset((n) => n.endsWith('.dmg'));
        if (dmg == null) return null;
        return PlatformUpdateAsset(
          url: dmg.value,
          fileName: dmg.key,
          isDirectInstallable: true,
        );

      case TargetPlatform.linux:
        final isDebian =
            isDebianLinuxOverride ?? File('/etc/debian_version').existsSync();
        final deb = findAsset((n) => n.endsWith('.deb'));
        final appImage = findAsset((n) => n.endsWith('.appimage'));
        final chosen = isDebian ? (deb ?? appImage) : (appImage ?? deb);
        if (chosen == null) return null;
        return PlatformUpdateAsset(
          url: chosen.value,
          fileName: chosen.key.endsWith('.appimage')
              ? 'euphony-linux-x86_64.AppImage'
              : chosen.key,
          isDirectInstallable: true,
        );

      case TargetPlatform.iOS:
        final ipa = findAsset((n) => n.endsWith('.ipa'));
        if (ipa == null) return null;
        return PlatformUpdateAsset(
          url: ipa.value,
          fileName: ipa.key,
          isDirectInstallable: false,
        );

      case TargetPlatform.fuchsia:
        return null;
    }
  }

  /// Downloads [url] inside the app with live progress and launches the OS
  /// installer. Falls back to [openInBrowser] only for Web / iOS or non-direct
  /// formats.
  Future<String?> downloadAndInstall(
    String url, {
    String fileName = 'euphony-update.apk',
    bool isDirectInstallable = true,
    void Function(double progress, int received, int total)? onProgress,
  }) async {
    if (kIsWeb || !isDirectInstallable || Platform.isIOS) {
      return openInBrowser(url);
    }

    try {
      final Directory dir;
      if (Platform.isAndroid) {
        dir = await getApplicationSupportDirectory();
      } else {
        dir = (await getDownloadsDirectory()) ?? await getTemporaryDirectory();
      }

      final file = File('${dir.path}${Platform.pathSeparator}$fileName');
      if (file.existsSync()) {
        await file.delete();
      }

      await _dio.download(
        url,
        file.path,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress?.call(received / total, received, total);
          }
        },
      );

      if (Platform.isAndroid) {
        final result = await OpenFilex.open(
          file.path,
          type: 'application/vnd.android.package-archive',
        );
        if (result.type != ResultType.done) {
          return 'Could not start installer: ${result.message}';
        }
        return null;
      }

      if (Platform.isWindows) {
        try {
          await Process.start(
            file.path,
            const [],
            mode: ProcessStartMode.detached,
          );
          return null;
        } catch (_) {
          final result = await OpenFilex.open(file.path);
          if (result.type != ResultType.done) {
            return 'Downloaded to ${file.path}, but could not launch installer: ${result.message}';
          }
          return null;
        }
      }

      if (Platform.isMacOS) {
        try {
          await Process.start(
            'open',
            [file.path],
            mode: ProcessStartMode.detached,
          );
          return null;
        } catch (_) {
          final result = await OpenFilex.open(file.path);
          if (result.type != ResultType.done) {
            return 'Downloaded to ${file.path}, but could not open DMG: ${result.message}';
          }
          return null;
        }
      }

      if (Platform.isLinux) {
        if (fileName.toLowerCase().endsWith('.appimage')) {
          await Process.run('chmod', ['+x', file.path]);
          try {
            await Process.start(
              file.path,
              const [],
              mode: ProcessStartMode.detached,
            );
            return null;
          } catch (_) {
            await Process.start(
              'xdg-open',
              [file.parent.path],
              mode: ProcessStartMode.detached,
            );
            return null;
          }
        }
        final result = await OpenFilex.open(file.path);
        if (result.type != ResultType.done) {
          try {
            await Process.start(
              'xdg-open',
              [file.path],
              mode: ProcessStartMode.detached,
            );
            return null;
          } catch (e) {
            return 'Downloaded to ${file.path}, but could not open package: $e';
          }
        }
        return null;
      }

      return openInBrowser(url);
    } catch (e) {
      return 'Failed to download update: $e';
    }
  }

  /// Opens [url] in the system browser. Returns `null` on success or an error string.
  static Future<String?> openInBrowser(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return 'Invalid URL.';
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return null;
      final fallback = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );
      return fallback ? null : 'Could not open the browser.';
    } catch (e) {
      return 'Could not open the browser: $e';
    }
  }

  /// Opens the release page for [info] in the system browser.
  static Future<String?> openReleasePage(UpdateInfo info) {
    return openInBrowser(info.releaseUrl);
  }
}
