import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_config.dart';
import 'core/localization/generated/app_localizations.dart';
import 'core/localization/locale_provider.dart';
import 'core/routing/app_router.dart';
import 'core/services/push_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final push = ref.read(pushNotificationServiceProvider);
      await push.start();
      if (ref.read(authControllerProvider).isAuthenticated) {
        await push.registerCurrentToken();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (previous, next) {
      if (next.isAuthenticated && previous?.isAuthenticated != true) {
        ref.read(pushNotificationServiceProvider).registerCurrentToken();
      }
    });

    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppConfig.displayName,
      debugShowCheckedModeBanner: AppConfig.showDebugBanner,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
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
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
