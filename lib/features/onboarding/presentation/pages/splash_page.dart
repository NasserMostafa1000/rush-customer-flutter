import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/rush_animated_splash.dart';

/// Designed splash — cream canvas + composed Rush wordmark (matches brand asset).
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    ref.read(sharedPreferencesProvider).remove(StorageKeys.guestMode);
    // Safety net in case the animation callback never fires.
    _timer = Timer(
      RushAnimatedSplash.duration + const Duration(milliseconds: 600),
      _goNext,
    );
  }

  bool _left = false;

  void _goNext() {
    if (!mounted || _left) return;
    _left = true;
    final auth = ref.read(authControllerProvider);
    final onboarded = ref.read(onboardingCompletedProvider);

    if (auth.isAuthenticated) {
      context.go(RoutePaths.home);
    } else if (!onboarded) {
      context.go(RoutePaths.welcome);
    } else {
      context.go(RoutePaths.login);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RushAnimatedSplash.background,
      body: RushAnimatedSplash(onFinished: _goNext),
    );
  }
}
