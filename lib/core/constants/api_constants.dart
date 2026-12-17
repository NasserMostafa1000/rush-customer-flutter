/// Relative API paths for Rush-Backend (`/api/v1` via Dio [baseUrl]).
///
/// Hosts live in `ApiConfig` / `EnvConfig.apiBaseUrl` only.
abstract final class ApiConstants {
  // ── Headers ──────────────────────────────────────────────────────────────
  static const String headerContentType = 'Content-Type';
  static const String appVersion = '/app-version/customer';
  static const String headerAccept = 'Accept';
  static const String headerAuthorization = 'Authorization';
  static const String headerAcceptLanguage = 'Accept-Language';
  static const String contentTypeJson = 'application/json';

  // ── Catalog (public) ─────────────────────────────────────────────────────
  static const String services = '/services';
  static const String deliveryPreferences = '/delivery-preferences';
  static const String deliverySpeeds = '/delivery-speeds';
  static const String transportations = '/transportations';
  static const String loyalty = '/loyalty';
  static const String loyaltyHistory = '/loyalty/history';
  static const String loyaltyRedeem = '/loyalty/redeem';

  /// Public CMS legal docs (`audience` = customer|driver, `doc` = terms|privacy).
  static String legal(String audience, String doc) => '/legal/$audience/$doc';

  // ── Auth ─────────────────────────────────────────────────────────────────
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String phoneCheck = '/auth/phone/check';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String accountDeletionSummary = '/auth/account/deletion-summary';
  static const String accountDelete = '/auth/account/delete';
  static const String recoveryOptions = '/auth/recovery/options';
  static const String recoveryEmailCode = '/auth/recovery/email-code';
  static const String recovery = '/auth/recovery';
  static const String language = '/auth/language';
  static const String profile = '/auth/profile';
  static const String password = '/auth/password';
  static const String location = '/auth/location';
  static const String deviceTokens = '/auth/device-tokens';
  static const String routePreview = '/routes/preview';
  static const String acceptTerms = '/auth/terms/accept';

  // ── Orders ───────────────────────────────────────────────────────────────
  static const String orders = '/orders';
  static String order(String id) => '/orders/$id';
  static String orderTracking(String id) => '/orders/$id/tracking';
  static String orderReceipt(String id) => '/orders/$id/receipt';
  static String orderPaymentStatus(String id) => '/orders/$id/payment-status';
  static String orderCancel(String id) => '/orders/$id/cancel';
  static String orderRate(String id) => '/orders/$id/rate';
  static String orderDropoff(String id) => '/orders/$id/dropoff';

  // ── Addresses ────────────────────────────────────────────────────────────
  static const String addresses = '/addresses';
  static const String paymentMethods = '/payment-methods';
  static const String paymentMethodsSetup = '/payment-methods/setup-intent';
  static String paymentMethod(String id) => '/payment-methods/$id';
  static String paymentMethodDefault(String id) =>
      '/payment-methods/$id/default';
  static String address(int id) => '/addresses/$id';

  // ── Notifications ────────────────────────────────────────────────────────
  static const String notifications = '/notifications';
  static const String notificationsReadAll = '/notifications/read-all';
  static String notificationRead(String id) => '/notifications/$id/read';

  // ── Support ──────────────────────────────────────────────────────────────
  static const String supportTickets = '/support/tickets';
  static String supportTicket(String id) => '/support/tickets/$id';
}
