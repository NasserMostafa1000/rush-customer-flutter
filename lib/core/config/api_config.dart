import 'package:flutter/foundation.dart';

import 'env_config.dart';

/// Single source of truth for Rush-Backend base URLs.
///
/// **Always** build HTTP calls from [EnvConfig.apiBaseUrl] + [ApiConstants]
/// paths. Do not hard-code hosts in features.
///
/// Local backends:
/// - Android emulator → [emulatorLoopback]
/// - iOS simulator / desktop → [localhost]
/// - Physical device on LAN → pass `--dart-define=API_BASE_URL=http://<PC-IP>:8010/api/v1`
abstract final class ApiConfig {
  /// Port used by `php artisan serve --port=8010`.
  static const int localPort = 8010;

  /// Path prefix shared by every Rush endpoint.
  static const String apiPrefix = '/api/v1';

  static const String localhostHost = '127.0.0.1';
  static const String emulatorHost = '10.0.2.2';

  /// Optional full override: `--dart-define=API_BASE_URL=http://192.168.1.5:8010/api/v1`
  static const String baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  /// Optional host-only override for LAN devices:
  /// `--dart-define=API_HOST=192.168.1.107`
  static const String hostOverride = String.fromEnvironment('API_HOST');

  static String get localhost => _url(localhostHost);
  static String get emulatorLoopback => _url(emulatorHost);

  static String get staging => 'https://staging-api.rush.ae$apiPrefix';
  static String get production => 'https://api.rushapp.ae$apiPrefix';

  /// Resolved base URL for the current [Environment].
  ///
  /// Store and TestFlight builds are compiled without `--dart-define=ENV`, so a
  /// release build uses the live API. Local debug builds keep the emulator URL
  /// unless `ENV` or `API_BASE_URL` is passed.
  static String resolve(Environment environment) {
    if (baseUrlOverride.isNotEmpty) {
      return _normalizeBase(baseUrlOverride);
    }
    if (hostOverride.isNotEmpty) {
      return _url(hostOverride);
    }
    if (environment == Environment.development && kReleaseMode) {
      return production;
    }
    return switch (environment) {
      Environment.development => emulatorLoopback,
      Environment.staging => staging,
      Environment.production => production,
    };
  }

  static String _url(String host) {
    final cleaned = host
        .replaceFirst(RegExp(r'^https?://'), '')
        .split('/')
        .first
        .trim();
    return _normalizeBase('http://$cleaned:$localPort$apiPrefix');
  }

  static String _normalizeBase(String url) {
    var u = url.trim();
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    if (!u.endsWith(apiPrefix)) {
      // Accept host-only or origin-only overrides.
      if (!u.contains('/api/')) {
        u = '$u$apiPrefix';
      }
    }
    return u;
  }
}
