/// Centralized asset path references.
///
/// Prefer these constants over raw strings in widgets. PNGs are produced by
/// `tool/generate_assets.ps1` (System.Drawing) in the Rush brand green.
abstract final class AssetPaths {
  // ── Images ───────────────────────────────────────────────────────────────
  static const String images = 'assets/images';
  static const String logo = '$images/logo.png';
  static const String logoWhite = '$images/logo_white.png';
  static const String logoMark = '$images/logo_mark.png';

  // Branding from Figma Splash & Onboarding
  static const String _branding = '$images/branding';
  static const String logoWordmark = '$_branding/logo_wordmark.png';
  static const String welcomeHero = '$_branding/welcome_hero.png';
  static const String onboardingPickup = '$_branding/onboarding_pickup.png';
  static const String onboardingTracking = '$_branding/onboarding_tracking.png';
  static const String homeHeroScooter = '$_branding/home_hero_scooter.jpg';
  static const String homeRouteMap = '$_branding/home_route_map.png';
  static const String homePackageBox = '$_branding/home_package_box.png';
  static const String homeReceiveBox = '$_branding/home_receive_box.png';
  static const String homeShoppingBag = '$_branding/home_shopping_bag.png';
  static const String aboutRush = '$_branding/about_rush.png';

  /// Store multiple-order flow hero.
  static const String _storeMulti = '$images/store_multi';
  static const String storeMultiHero = '$_storeMulti/hero_store.png';
  static const String paymentSuccess = '$_branding/payment_success.png';

  // ── Icons ────────────────────────────────────────────────────────────────
  static const String icons = 'assets/icons';

  // Services (+ vehicles / speed share the same folder)
  static const String _services = '$icons/services';
  static const String iconSendPackage = '$_services/send_package.png';
  static const String iconReceivePackage = '$_services/receive_package.png';
  static const String iconPersonalShopping = '$_services/personal_shopping.png';
  static const String iconRequestDelivery = '$_services/request_delivery.png';
  static const String iconMotorcycle = '$_services/motorcycle.png';
  static const String iconCar = '$_services/car.png';
  /// Store flow — Single Order (Send/Receive package).
  static const String iconSingleOrder = '$_services/single_order.png';
  /// Store flow — Multiple Orders (Send/Receive package).
  static const String iconMultipleOrders = '$_services/multiple_orders.png';
  static const String iconRushSpeed = '$_services/rush_speed.png';
  static const String iconStandardSpeed = '$_services/standard_speed.png';

  // Delivery preferences (Don't knock / Ring bell / Reception / Call)
  static const String _prefs = '$icons/prefs';
  static const String iconPrefDontKnock = '$_prefs/dont_knock.png';
  static const String iconPrefRingBell = '$_prefs/ring_bell.png';
  static const String iconPrefReception = '$_prefs/reception.png';
  static const String iconPrefCallArrival = '$_prefs/call_arrival.png';

  // UI icons extracted from Figma Rush.zip sheets
  static const String _ui = '$icons/ui';
  static const String iconOffersHeader = '$_ui/offers_header.png';
  static const String iconPromo = '$_ui/promo.png';
  static const String iconLoyaltyGift = '$_ui/loyalty_gift.png';
  static const String iconTipDriver = '$_ui/tip_driver.png';
  static const String iconPickupDot = '$_ui/pickup_dot.png';
  static const String iconDropoffDot = '$_ui/dropoff_dot.png';
  static const String iconInfoCircle = '$_ui/info_circle.png';
  static const String iconOrderBox = '$_ui/order_box.png';
  static const String iconPaymentCard = '$_ui/payment_card.png';
  static const String iconPaymentCalendar = '$_ui/payment_calendar.png';
  static const String iconPaymentReceipt = '$_ui/payment_receipt.png';
  static const String iconCopy = '$_ui/copy.png';
  static const String iconDownload = '$_ui/download.png';

  // Social (About Rush)
  static const String _social = '$icons/social';
  static const String iconSocialInstagram = '$_social/instagram.png';
  static const String iconSocialFacebook = '$_social/facebook.png';
  static const String iconSocialTikTok = '$_social/tiktok.png';
  static const String iconSocialLinkedIn = '$_social/linkedin.png';
  static const String iconSocialX = '$_social/x.png';

  // Auth
  static const String _auth = '$icons/auth';
  static const String iconGoogle = '$_auth/google.png';
  static const String iconApple = '$_auth/apple.png';

  // Bottom navigation (outline = inactive, filled = active)
  static const String _nav = '$icons/nav';
  static const String navHome = '$_nav/home.png';
  static const String navHomeFilled = '$_nav/home_filled.png';
  static const String navOrders = '$_nav/orders.png';
  static const String navOrdersFilled = '$_nav/orders_filled.png';
  static const String navSupport = '$_nav/support.png';
  static const String navSupportFilled = '$_nav/support_filled.png';
  static const String navProfile = '$_nav/profile.png';
  static const String navProfileFilled = '$_nav/profile_filled.png';

  // ── Translations (ARB source of truth lives under lib/core/localization) ─
  static const String translations = 'assets/translations';
}
