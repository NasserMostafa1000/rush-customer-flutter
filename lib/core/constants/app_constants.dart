/// App-wide constants that are not environment-specific.
abstract final class AppConstants {
  static const String appName = 'Rush';
  static const String appVersion = '1.0.0';

  /// Default locale codes.
  static const String defaultLocale = 'en';
  static const String arabicLocale = 'ar';
  static const String englishLocale = 'en';

  static const List<String> supportedLocales = [
    englishLocale,
    arabicLocale,
  ];

  /// Pagination defaults.
  static const int defaultPageSize = 20;
  static const int defaultPage = 1;

  /// Animation durations.
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  /// Debounce / throttle.
  static const Duration searchDebounce = Duration(milliseconds: 400);
}
