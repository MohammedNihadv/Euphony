import 'dart:convert';

import 'package:meta/meta.dart';

/// Description of an InnerTube `/player` client context.
///
/// Externalising this list into `config/player_clients.json` lets Euphony pick
/// up new YouTube client versions automatically if YouTube blocks an older
/// client, without waiting for users to install a new app release.
@immutable
class PlayerClientProfile {
  const PlayerClientProfile({
    required this.clientName,
    required this.clientVersion,
    required this.userAgent,
    this.androidSdkVersion,
    this.deviceMake,
    this.deviceModel,
    this.osName,
    this.osVersion,
    this.host = 'https://www.youtube.com/',
    this.requiresFreshVisitorId = false,
  });

  final String clientName;
  final String clientVersion;
  final String userAgent;
  final int? androidSdkVersion;
  final String? deviceMake;
  final String? deviceModel;
  final String? osName;
  final String? osVersion;
  final String host;
  final bool requiresFreshVisitorId;

  /// Unique fingerprint used to avoid retrying an unchanged profile.
  String get signatureKey =>
      '$clientName|$clientVersion|$userAgent|$androidSdkVersion|'
      '$deviceMake|$deviceModel|$osName|$osVersion|$host';

  Map<String, dynamic> toJson() => {
    'clientName': clientName,
    'clientVersion': clientVersion,
    'userAgent': userAgent,
    if (androidSdkVersion != null) 'androidSdkVersion': androidSdkVersion,
    if (deviceMake != null) 'deviceMake': deviceMake,
    if (deviceModel != null) 'deviceModel': deviceModel,
    if (osName != null) 'osName': osName,
    if (osVersion != null) 'osVersion': osVersion,
    'host': host,
    if (requiresFreshVisitorId) 'requiresFreshVisitorId': true,
  };

  /// Parses a profile from JSON, returning `null` if required fields are
  /// missing or [host] points outside YouTube domains.
  static PlayerClientProfile? fromJson(Map<String, dynamic> json) {
    final name = json['clientName'];
    final version = json['clientVersion'];
    final ua = json['userAgent'];
    if (name is! String ||
        name.trim().isEmpty ||
        version is! String ||
        version.trim().isEmpty ||
        ua is! String ||
        ua.trim().isEmpty) {
      return null;
    }

    final rawHost = json['host'];
    final host = _sanitiseHost(rawHost is String ? rawHost : null);
    if (host == null) return null;

    final sdk = json['androidSdkVersion'];
    return PlayerClientProfile(
      clientName: name.trim(),
      clientVersion: version.trim(),
      userAgent: ua.trim(),
      androidSdkVersion: sdk is num ? sdk.toInt() : null,
      deviceMake: _nonEmpty(json['deviceMake']),
      deviceModel: _nonEmpty(json['deviceModel']),
      osName: _nonEmpty(json['osName']),
      osVersion: _nonEmpty(json['osVersion']),
      host: host,
      requiresFreshVisitorId: json['requiresFreshVisitorId'] == true,
    );
  }

  static String? _nonEmpty(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  /// Restricts player hosts strictly to official HTTPS YouTube endpoints so
  /// remote config updates can never redirect traffic elsewhere.
  static String? _sanitiseHost(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return 'https://www.youtube.com/';
    }
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'https') return null;
    if (uri.host != 'www.youtube.com' && uri.host != 'music.youtube.com') {
      return null;
    }
    return 'https://${uri.host}/';
  }
}

/// Built-in player client profiles shipped with the app.
const List<PlayerClientProfile> defaultPlayerClients = [
  PlayerClientProfile(
    clientName: 'VISIONOS',
    clientVersion: '1.02',
    userAgent:
        'Mozilla/5.0 (Macintosh; Intel Mac OS X 15_7_3) '
        'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/26.0 Safari/605.1.15',
    deviceMake: 'Apple',
    deviceModel: 'RealityDevice17,1',
    osName: 'visionOS',
    osVersion: '26.5.23O471',
    host: 'https://www.youtube.com/',
    requiresFreshVisitorId: true,
  ),
  PlayerClientProfile(
    clientName: 'IOS_PRODUCER',
    clientVersion: '0.147.945',
    userAgent:
        'com.google.ios.youtubeproducer/0.147.945 '
        '(iPhone16,2; U; CPU iOS 18_3_2 like Mac OS X;)',
    deviceMake: 'Apple',
    deviceModel: 'iPhone16,2',
    osName: 'iPhone',
    osVersion: '18.3.2.22D82',
    host: 'https://www.youtube.com/',
  ),
  PlayerClientProfile(
    clientName: 'ANDROID_VR',
    clientVersion: '1.65.10',
    userAgent:
        'com.google.android.apps.youtube.vr.oculus/1.65.10 '
        '(Linux; U; Android 12L; eureka-user Build/SQ3A.220605.009.A1) gzip',
    androidSdkVersion: 32,
    deviceMake: 'Oculus',
    deviceModel: 'Quest 3',
    osName: 'Android',
    osVersion: '12L',
    host: 'https://www.youtube.com/',
  ),
];

/// Parses a `player_clients.json` payload into validated profiles.
/// Returns `null` if the payload is malformed or yields zero valid profiles.
List<PlayerClientProfile>? parsePlayerClientConfig(Object? raw) {
  try {
    final Object? decoded = raw is String ? json.decode(raw) : raw;
    if (decoded is! Map<String, dynamic>) return null;
    final list = decoded['clients'];
    if (list is! List) return null;
    final parsed = <PlayerClientProfile>[];
    for (final item in list) {
      if (item is Map<String, dynamic>) {
        final profile = PlayerClientProfile.fromJson(item);
        if (profile != null) parsed.add(profile);
      }
    }
    return parsed.isEmpty ? null : parsed;
  } catch (_) {
    return null;
  }
}

/// Persistent cache for dynamically fetched [PlayerClientProfile] lists.
abstract interface class PlayerClientConfigStore {
  List<PlayerClientProfile>? read();

  DateTime? lastFetchedAt();

  Future<void> write(List<PlayerClientProfile> profiles, DateTime fetchedAt);
}

/// In-memory [PlayerClientConfigStore] used as the default in tests.
class MemoryPlayerClientConfigStore implements PlayerClientConfigStore {
  List<PlayerClientProfile>? _profiles;
  DateTime? _fetchedAt;

  @override
  List<PlayerClientProfile>? read() => _profiles;

  @override
  DateTime? lastFetchedAt() => _fetchedAt;

  @override
  Future<void> write(
    List<PlayerClientProfile> profiles,
    DateTime fetchedAt,
  ) async {
    _profiles = List<PlayerClientProfile>.unmodifiable(profiles);
    _fetchedAt = fetchedAt;
  }
}
