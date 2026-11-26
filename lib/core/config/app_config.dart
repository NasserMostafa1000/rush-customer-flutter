import 'env_config.dart';

/// High-level application configuration derived from [EnvConfig].
abstract final class AppConfig {
  static const String appName = 'Rush';
  static const String appVersion = '1.0.0';
  static const String packageName = 'com.rush.delivery';

  static String get displayName {
    if (EnvConfig.isProduction) return appName;
    return '$appName (${EnvConfig.environment.name})';
  }

  static bool get showDebugBanner => EnvConfig.isDevelopment;
}
