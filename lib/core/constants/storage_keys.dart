/// Keys used with local / secure storage.
abstract final class StorageKeys {
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String locale = 'app_locale';
  static const String themeMode = 'theme_mode';
  static const String onboardingCompleted = 'onboarding_completed';
  /// Bumped when Splash/Welcome/Onboarding design changes — resets intro once.
  static const String introVersion = 'intro_version';
  static const String userId = 'user_id';
  static const String userJson = 'user_json';
  static const String guestMode = 'guest_mode';
  static const String defaultPayment = 'default_payment';

  /// Code from an invite link, kept until the new account is created.
  static const String pendingInviteCode = 'pending_invite_code';
}

