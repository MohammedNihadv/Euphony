import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../log.dart';

final _log = logFor('permissions');
Future<void>? _pendingNotificationRequest;

/// Requests notification permission on Android 13+ (API 33+) so foreground
/// playback notifications and lock screen media controls are not blocked by the OS.
Future<void> ensureNotificationPermission() {
  if (kIsWeb || !Platform.isAndroid) return Future<void>.value();
  return _pendingNotificationRequest ??= _requestNotificationPermission().whenComplete(
    () => _pendingNotificationRequest = null,
  );
}

Future<void> _requestNotificationPermission() async {
  try {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      _log.info(
        'requesting Android notification permission for media controls',
      );
      final result = await Permission.notification.request();
      _log.info('notification permission status: $result');
    }
  } catch (e, st) {
    _log.warning('failed to request notification permission: $e\n$st');
  }
}
