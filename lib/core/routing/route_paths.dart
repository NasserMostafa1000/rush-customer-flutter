/// Path strings used by GoRouter.
///
/// Keep paths here — never hard-code route strings in widgets.
abstract final class RoutePaths {
  // ── Entry ────────────────────────────────────────────────────────────────
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';

  // ── Bottom-nav shell ─────────────────────────────────────────────────────
  static const String home = '/home';

  /// Target of `rush://app/invite/CODE` invite links.
  static const String invite = '/invite/:code';
  static const String orders = '/orders';
  static const String support = '/support';
  static const String assistant = '/assistant';
  static const String profile = '/profile';

  // ── Orders / checkout ────────────────────────────────────────────────────
  static const String servicePicker = '/service-picker';
  static const String createOrder = '/create-order/:serviceId';
  static const String locationPicker = '/location-picker';
  static const String orderConfirmed = '/order-confirmed/:id';
  static const String orderDetail = '/order/:id';
  static const String tracking = '/tracking/:id';
  static const String receipt = '/receipt/:id';

  // ── Account ──────────────────────────────────────────────────────────────
  static const String addresses = '/addresses';
  static const String addressEdit = '/addresses/edit';
  static const String payments = '/payments';
  static const String addCard = '/payments/add-card';
  static const String paymentMethods = '/payments/cards';
  static const String loyalty = '/loyalty';
  static const String notifications = '/notifications';
  static const String editProfile = '/profile/edit';
  static const String changePassword = '/profile/change-password';
  static const String deleteAccount = '/profile/delete-account';
  static const String recoverAccount = '/recover-account';
  static const String settings = '/settings';
  static const String language = '/settings/language';
  static const String about = '/about';
  static const String terms = '/terms';
  static const String privacy = '/privacy';

  // ── Support ──────────────────────────────────────────────────────────────
  static const String createTicket = '/ticket/new';
  static const String tickets = '/tickets';
  static const String ticketDetail = '/ticket/:id';

  // ── Builders ─────────────────────────────────────────────────────────────
  static String createOrderPath(int serviceId) => '/create-order/$serviceId';
  static String orderConfirmedPath(String id) => '/order-confirmed/$id';
  static String orderDetailPath(String id) => '/order/$id';
  static String trackingPath(String id) => '/tracking/$id';
  static String receiptPath(String id) => '/receipt/$id';
  static String ticketDetailPath(String id) => '/ticket/$id';
}
