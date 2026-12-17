import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/localization/generated/app_localizations.dart';
import 'core/localization/locale_provider.dart';
import 'core/localization/tr.dart';
import 'core/network/session_expiry.dart';
import 'core/routing/app_router.dart';
import 'core/routing/route_paths.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/app_update/presentation/widgets/app_update_gate.dart';
import 'features/authentication/presentation/providers/auth_providers.dart';

/// Root application widget.
class RushApp extends ConsumerStatefulWidget {
  const RushApp({super.key});

  @override
  ConsumerState<RushApp> createState() => _RushAppState();
}

class _RushAppState extends ConsumerState<RushApp> {
  @override
  void initState() {
    super.initState();
    ref.read(sessionExpiryProvider).onExpired = _onSessionExpired;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final push = ref.read(pushNotificationServiceProvider);
      await push.start();
      if (ref.read(authControllerProvider).isAuthenticated) {
        await push.registerCurrentToken();
      }
    });
  }

  @override
  void dispose() {
    ref.read(sessionExpiryProvider).onExpired = null;
    super.dispose();
  }

  Future<void> _onSessionExpired() async {
    if (!mounted) return;
    if (!ref.read(authControllerProvider).isAuthenticated) return;
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) return;
    final router = ref.read(appRouterProvider);
    final path = router.state.uri.path;
    if (path == RoutePaths.login ||
        path == RoutePaths.register ||
        path == RoutePaths.otp ||
        path == RoutePaths.splash) {
      return;
    }
    router.go(RoutePaths.login);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (next.isAuthenticated && previous?.isAuthenticated != true) {
        ref.read(pushNotificationServiceProvider).registerCurrentToken();
      }
    });

    final router = ref.watch(appRouterProvider);
    final locale = ref.watch(localeProvider);
    trLanguage = locale.languageCode;

    return MaterialApp.router(
      // Remount when language changes so every screen picks up the new text.
      key: ValueKey('rush-customer-${locale.languageCode}'),
      title: AppConfig.displayName,
      debugShowCheckedModeBanner: AppConfig.showDebugBanner,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      // The screens are designed white; dark mode hid text (white on white),
      // so the app always uses the light theme.
      themeMode: ThemeMode.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        final overlay = AppTheme.systemUiFor(brightness);
        SystemChrome.setSystemUIOverlayStyle(overlay);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay,
          // Tapping anywhere outside a text field hides the keyboard.
          // Buttons/fields win the gesture arena, so their taps still work.
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: AppUpdateGate(child: child ?? const SizedBox.shrink()),
          ),
        );
      },
    );
  }
}
