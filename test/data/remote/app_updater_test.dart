import 'package:euphony/app/update_prompt.dart';
import 'package:euphony/data/remote/app_updater.dart';
import 'package:euphony/data/remote/update_checker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleReleasePayload = <String, dynamic>{
    'tag_name': 'v1.0.5',
    'html_url': 'https://github.com/MohammedNihadv/Euphony/releases/tag/v1.0.5',
    'body': '- Playback fix',
    'assets': [
      {
        'name': 'app-arm64-v8a-release.apk',
        'browser_download_url':
            'https://example.com/v1.0.5/app-arm64-v8a-release.apk',
      },
      {
        'name': 'app-fdroid-arm64-v8a-release.apk',
        'browser_download_url':
            'https://example.com/v1.0.5/app-fdroid-arm64-v8a-release.apk',
      },
      {
        'name': 'euphony-windows-setup.exe',
        'browser_download_url':
            'https://example.com/v1.0.5/euphony-windows-setup.exe',
      },
      {
        'name': 'euphony-macos.dmg',
        'browser_download_url': 'https://example.com/v1.0.5/euphony-macos.dmg',
      },
      {
        'name': 'euphony-linux-amd64.deb',
        'browser_download_url':
            'https://example.com/v1.0.5/euphony-linux-amd64.deb',
      },
      {
        'name': 'euphony-linux-x86_64.AppImage',
        'browser_download_url':
            'https://example.com/v1.0.5/euphony-linux-x86_64.AppImage',
      },
      {
        'name': 'euphony-ios.ipa',
        'browser_download_url': 'https://example.com/v1.0.5/euphony-ios.ipa',
      },
    ],
  };

  group('UpdateChecker & AppUpdater', () {
    test('parses all platform assets and detects newer version', () {
      final info = UpdateChecker.parseReleaseResponse(
        sampleReleasePayload,
        currentVersion: '1.0.4',
      );
      expect(info.hasUpdate, isTrue);
      expect(info.latestVersion, '1.0.5');
      expect(info.assets.length, 7);
      expect(info.apkAssets.length, 2);
    });

    test('selects Windows .exe installer on Windows', () async {
      final info = UpdateChecker.parseReleaseResponse(
        sampleReleasePayload,
        currentVersion: '1.0.4',
      );
      final picked = await AppUpdater.pickDownloadForCurrentPlatform(
        info,
        platformOverride: TargetPlatform.windows,
      );
      expect(picked, isNotNull);
      expect(picked!.fileName, 'euphony-windows-setup.exe');
      expect(picked.url, endsWith('euphony-windows-setup.exe'));
      expect(picked.isDirectInstallable, isTrue);
    });

    test('selects macOS .dmg on macOS', () async {
      final info = UpdateChecker.parseReleaseResponse(
        sampleReleasePayload,
        currentVersion: '1.0.4',
      );
      final picked = await AppUpdater.pickDownloadForCurrentPlatform(
        info,
        platformOverride: TargetPlatform.macOS,
      );
      expect(picked, isNotNull);
      expect(picked!.fileName, 'euphony-macos.dmg');
      expect(picked.isDirectInstallable, isTrue);
    });

    test('selects .deb on Debian Linux and .AppImage otherwise', () async {
      final info = UpdateChecker.parseReleaseResponse(
        sampleReleasePayload,
        currentVersion: '1.0.4',
      );
      final debPick = await AppUpdater.pickDownloadForCurrentPlatform(
        info,
        platformOverride: TargetPlatform.linux,
        isDebianLinuxOverride: true,
      );
      expect(debPick!.fileName, 'euphony-linux-amd64.deb');
      expect(debPick.isDirectInstallable, isTrue);

      final appImagePick = await AppUpdater.pickDownloadForCurrentPlatform(
        info,
        platformOverride: TargetPlatform.linux,
        isDebianLinuxOverride: false,
      );
      expect(appImagePick!.fileName, 'euphony-linux-x86_64.AppImage');
      expect(appImagePick.isDirectInstallable, isTrue);
    });

    test('selects direct non-fdroid APK on Android', () async {
      final info = UpdateChecker.parseReleaseResponse(
        sampleReleasePayload,
        currentVersion: '1.0.4',
      );
      final picked = await AppUpdater.pickDownloadForCurrentPlatform(
        info,
        platformOverride: TargetPlatform.android,
        androidAbisOverride: ['arm64-v8a'],
      );
      expect(picked, isNotNull);
      expect(picked!.url, endsWith('app-arm64-v8a-release.apk'));
      expect(picked.url, isNot(contains('fdroid')));
      expect(picked.isDirectInstallable, isTrue);
    });

    test('selects .ipa with browser fallback flag on iOS', () async {
      final info = UpdateChecker.parseReleaseResponse(
        sampleReleasePayload,
        currentVersion: '1.0.4',
      );
      final picked = await AppUpdater.pickDownloadForCurrentPlatform(
        info,
        platformOverride: TargetPlatform.iOS,
      );
      expect(picked, isNotNull);
      expect(picked!.fileName, 'euphony-ios.ipa');
      expect(picked.isDirectInstallable, isFalse);
    });
  });

  group('UpdatePrompt.maybePromptOnLaunch', () {
    testWidgets('shows update dialog automatically when hasUpdate is true', (
      tester,
    ) async {
      UpdatePrompt.resetSessionForTest();
      final info = UpdateChecker.parseReleaseResponse(
        sampleReleasePayload,
        currentVersion: '1.0.4',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            updateCheckFutureProvider.overrideWith((ref) async => info),
          ],
          child: MaterialApp(
            home: Consumer(
              builder: (context, ref, _) {
                return Scaffold(
                  body: Builder(
                    builder: (btnContext) => TextButton(
                      onPressed: () =>
                          UpdatePrompt.maybePromptOnLaunch(btnContext, ref),
                      child: const Text('Trigger'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pumpAndSettle();

      expect(find.text('NEW UPDATE READY'), findsOneWidget);
      expect(find.text('Euphony v1.0.5'), findsOneWidget);
    });
  });
}
