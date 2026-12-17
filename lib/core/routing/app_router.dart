import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/tr.dart';
import '../../features/account/presentation/recover_account_page.dart';
import '../../features/addresses/domain/entities/saved_address.dart';
import '../../features/addresses/presentation/pages/add_edit_address_page.dart';
import '../../features/addresses/presentation/pages/addresses_page.dart';
import '../../features/addresses/presentation/pages/location_picker_page.dart';
import '../../features/assistant/presentation/pages/assistant_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/otp_page.dart';
import '../../features/authentication/presentation/pages/register_page.dart';
import '../../features/checkout/presentation/pages/create_order_page.dart';
import '../../features/checkout/presentation/pages/order_confirmed_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/main_shell_page.dart';
import '../../features/home/presentation/pages/service_picker_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/presentation/pages/splash_page.dart';
import '../../features/onboarding/presentation/pages/welcome_page.dart';
import '../../features/orders/presentation/pages/order_detail_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/orders/presentation/pages/tracking_page.dart';
import '../../features/payments/presentation/pages/add_card_page.dart';
import '../../features/payments/presentation/pages/loyalty_page.dart';
import '../../features/payments/presentation/pages/payment_methods_page.dart';
import '../../features/payments/presentation/pages/payments_page.dart';
import '../../features/payments/presentation/pages/receipt_page.dart';
import '../../features/profile/presentation/pages/change_password_page.dart';
import '../../features/profile/presentation/pages/delete_account_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/profile/presentation/pages/info_pages.dart';
import '../../features/profile/presentation/pages/language_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/settings_page.dart';
import '../../features/support/presentation/pages/create_ticket_page.dart';
import '../../features/support/presentation/pages/support_page.dart';
import '../../features/support/presentation/pages/ticket_detail_page.dart';
import '../../features/support/presentation/pages/tickets_page.dart';
import '../services/storage_service.dart';
import 'route_names.dart';
import 'route_paths.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Central GoRouter — customer app flows wired to real pages.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: RoutePaths.splash,
        name: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: RoutePaths.invite,
        redirect: (context, state) {
          ref
              .read(sharedPreferencesProvider)
              .savePendingInvite(state.pathParameters['code']);
          return RoutePaths.splash;
        },
      ),
      GoRoute(
        path: RoutePaths.welcome,
        name: RouteNames.welcome,
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: RoutePaths.onboarding,
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: RoutePaths.register,
        name: RouteNames.register,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: RoutePaths.otp,
        name: RouteNames.otp,
        builder: (context, state) {
          final args = state.extra;
          if (args is! OtpArgs) {
            return const LoginPage();
          }
          return OtpPage(args: args);
        },
      ),

      // ── Bottom navigation shell ──────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShellPage(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.home,
                name: RouteNames.home,
                builder: (context, state) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.orders,
                name: RouteNames.orders,
                builder: (context, state) => const OrdersPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RoutePaths.profile,
                name: RouteNames.profile,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),

      // Support is header-only in Figma (not in bottom bar).
      GoRoute(
        path: RoutePaths.support,
        name: RouteNames.support,
        builder: (context, state) => const SupportPage(),
      ),
      GoRoute(
        path: RoutePaths.assistant,
        name: RouteNames.assistant,
        builder: (context, state) => const AssistantPage(),
      ),

      // ── Orders / checkout ────────────────────────────────────────────────
      GoRoute(
        path: RoutePaths.servicePicker,
        name: RouteNames.servicePicker,
        builder: (context, state) => const ServicePickerPage(),
      ),
      GoRoute(
        path: '/create-order/:serviceId',
        name: RouteNames.createOrder,
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['serviceId'] ?? '') ?? 1;
          final rush = state.uri.queryParameters['rush'] == '1';
          return CreateOrderPage(serviceId: id, rush: rush);
        },
      ),
      GoRoute(
        path: RoutePaths.locationPicker,
        name: RouteNames.locationPicker,
        builder: (context, state) {
          final args = state.extra;
          final pickerArgs = args is LocationPickerArgs
              ? args
              : LocationPickerArgs(title: tr('Location'));
          return LocationPickerPage(args: pickerArgs);
        },
      ),
      GoRoute(
        path: '/order-confirmed/:id',
        name: RouteNames.orderConfirmed,
        builder: (context, state) => OrderConfirmedPage(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/order/:id',
        name: RouteNames.orderDetail,
        builder: (context, state) => OrderDetailPage(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/tracking/:id',
        name: RouteNames.tracking,
        builder: (context, state) => TrackingPage(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/receipt/:id',
        name: RouteNames.receipt,
        builder: (context, state) => ReceiptPage(
          orderId: state.pathParameters['id'] ?? '',
        ),
      ),

      // ── Account ──────────────────────────────────────────────────────────
      GoRoute(
        path: RoutePaths.addresses,
        name: RouteNames.addresses,
        builder: (context, state) => const AddressesPage(),
      ),
      GoRoute(
        path: RoutePaths.addressEdit,
        name: RouteNames.addressEdit,
        builder: (context, state) {
          final existing =
              state.extra is SavedAddress ? state.extra! as SavedAddress : null;
          return AddEditAddressPage(existing: existing);
        },
      ),
      GoRoute(
        path: RoutePaths.payments,
        name: RouteNames.payments,
        builder: (context, state) => const PaymentsPage(),
      ),
      GoRoute(
        path: RoutePaths.paymentMethods,
        name: RouteNames.paymentMethods,
        builder: (context, state) => const PaymentMethodsPage(),
      ),
      GoRoute(
        path: RoutePaths.loyalty,
        name: RouteNames.loyalty,
        builder: (context, state) => const LoyaltyPage(),
      ),
      GoRoute(
        path: RoutePaths.addCard,
        name: RouteNames.addCard,
        builder: (context, state) => const AddCardPage(),
      ),
      GoRoute(
        path: RoutePaths.notifications,
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: RoutePaths.editProfile,
        name: RouteNames.editProfile,
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: RoutePaths.changePassword,
        name: RouteNames.changePassword,
        builder: (context, state) => const ChangePasswordPage(),
      ),
      GoRoute(
        path: RoutePaths.deleteAccount,
        name: RouteNames.deleteAccount,
        builder: (context, state) => const DeleteAccountPage(),
      ),
      GoRoute(
        path: RoutePaths.recoverAccount,
        name: RouteNames.recoverAccount,
        builder: (context, state) => const RecoverAccountPage(),
      ),
      GoRoute(
        path: RoutePaths.language,
        name: RouteNames.language,
        builder: (context, state) => const LanguagePage(),
      ),
      GoRoute(
        path: RoutePaths.settings,
        name: RouteNames.settings,
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: RoutePaths.about,
        name: RouteNames.about,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: RoutePaths.terms,
        name: RouteNames.terms,
        builder: (context, state) => const TermsPage(),
      ),
      GoRoute(
        path: RoutePaths.privacy,
        name: RouteNames.privacy,
        builder: (context, state) => const PrivacyPage(),
      ),

      // ── Support ──────────────────────────────────────────────────────────
      GoRoute(
        path: RoutePaths.createTicket,
        name: RouteNames.createTicket,
        builder: (context, state) => const CreateTicketPage(),
      ),
      GoRoute(
        path: RoutePaths.tickets,
        name: RouteNames.tickets,
        builder: (context, state) => const TicketsPage(),
      ),
      GoRoute(
        path: '/ticket/:id',
        name: RouteNames.ticketDetail,
        builder: (context, state) => TicketDetailPage(
          ticketId: state.pathParameters['id'] ?? '',
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.link_off_rounded, size: 48),
              const SizedBox(height: 12),
              Text(
                tr('Page not found'),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(state.uri.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go(RoutePaths.home),
                child: Text(tr('Go home')),
              ),
            ],
          ),
        ),
      ),
    ),
  );
});
