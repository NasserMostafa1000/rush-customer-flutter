// Renders screens at the Figma frame size (390 × 844) with the real fonts
// so they can be compared side by side with the design exports.
// Run: flutter test test/figma --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/core/localization/generated/app_localizations.dart';
import 'package:rush/core/services/storage_service.dart';
import 'package:rush/core/theme/app_theme.dart';
import 'package:rush/features/authentication/presentation/pages/login_page.dart';
import 'package:rush/features/authentication/presentation/pages/register_page.dart';
import 'package:rush/features/checkout/presentation/widgets/shopping_flow_steps.dart';
import 'package:rush/features/checkout/presentation/widgets/store_multi_order_steps.dart';
import 'package:rush/features/checkout/presentation/widgets/store_delivery_request_step.dart';
import 'package:rush/features/profile/presentation/pages/profile_page.dart';
import 'package:rush/features/profile/presentation/pages/settings_page.dart';
import 'package:rush/features/profile/presentation/pages/language_page.dart';
import 'package:rush/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:rush/features/profile/presentation/pages/info_pages.dart';
import 'package:rush/features/notifications/presentation/pages/notifications_page.dart';
import 'package:rush/features/support/presentation/pages/support_page.dart';
import 'package:rush/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:rush/features/onboarding/presentation/pages/welcome_page.dart';
import 'package:rush/features/orders/presentation/pages/orders_page.dart';
import 'package:rush/features/support/presentation/pages/create_ticket_page.dart';
import 'package:rush/features/home/presentation/pages/home_page.dart';
import 'package:rush/features/home/presentation/pages/service_picker_page.dart';
import 'package:rush/features/notifications/presentation/providers/notifications_providers.dart';
import 'package:rush/shared/widgets/rush_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final f in files) {
      final bytes = File('assets/fonts/$f').readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await family('Inter', [
    'Inter-Regular.ttf',
    'Inter-Medium.ttf',
    'Inter-SemiBold.ttf',
    'Inter-Bold.ttf',
  ]);
  await family('Tajawal', [
    'Tajawal-Regular.ttf',
    'Tajawal-Medium.ttf',
    'Tajawal-Bold.ttf',
  ]);
}

Future<void> _shot(WidgetTester tester, String name, Widget page) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  RushMap.placeholderForTests = true;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        unreadNotificationsCountProvider.overrideWithValue(1),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: page,
      ),
    ),
  );
  // Let images decode.
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final img = e.widget as Image;
      await precacheImage(img.image, e);
    }
  });
  await tester.pump(const Duration(milliseconds: 300));
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('shots/$name.png'));
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('home', (t) => _shot(t, 'home', const HomePage()));
  testWidgets('services', (t) => _shot(t, 'services', const ServicePickerPage()));
  testWidgets('sign_in', (t) => _shot(t, 'sign_in', const LoginPage()));
  testWidgets('sign_up', (t) => _shot(t, 'sign_up', const RegisterPage()));
  testWidgets('package_notes', (t) => _shot(t, 'package_notes', Scaffold(body: ShoppingPackageNotesStep(serviceId: 1, onBack: () {}, formKey: GlobalKey<FormState>()))));
  testWidgets('review', (t) => _shot(t, 'review', Scaffold(body: PackageReviewStep(serviceId: 1, onBack: () {}, onEditLocations: () {}, onEditPackage: () {}, onEditDelivery: () {}))));
  testWidgets('store_request', (t) => _shot(t, 'store_request', Scaffold(backgroundColor: const Color(0xFFF8FBF6), body: StoreDeliveryRequestStep(serviceId: 1, onBack: () {}))));
  testWidgets('store_leg', (t) => _shot(t, 'store_leg', Scaffold(body: StoreMultiOrderLegStep(serviceId: 1, orderIndex: 0, onBack: () {}, formKey: GlobalKey<FormState>()))));
  testWidgets('store_confirm', (t) => _shot(t, 'store_confirm', Scaffold(body: StoreMultiConfirmRouteStep(serviceId: 1, onBack: () {}, onEditOrder: (_) {}))));
  testWidgets('store_review', (t) => _shot(t, 'store_review', Scaffold(body: StoreMultiReviewStep(serviceId: 1, onBack: () {}))));
  testWidgets('ticket', (t) => _shot(t, 'ticket', const CreateTicketPage()));
  testWidgets('profile', (t) => _shot(t, 'profile', const ProfilePage()));
  testWidgets('settings', (t) => _shot(t, 'settings', const SettingsPage()));
  testWidgets('language', (t) => _shot(t, 'language', const LanguagePage()));
  testWidgets('editprofile', (t) => _shot(t, 'editprofile', const EditProfilePage()));
  testWidgets('about', (t) => _shot(t, 'about', const AboutPage()));
  testWidgets('notifications', (t) => _shot(t, 'notifications', const NotificationsPage()));
  testWidgets('support', (t) => _shot(t, 'support', const SupportPage()));
  testWidgets('onboarding', (t) => _shot(t, 'onboarding', const OnboardingPage()));
  testWidgets('welcome', (t) => _shot(t, 'welcome', const WelcomePage()));
  testWidgets('orders', (t) => _shot(t, 'orders', const OrdersPage()));
}
