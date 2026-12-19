import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/onboarding_route_art.dart';
import '../widgets/rush_brand_mark.dart';

/// Figma onboarding: Pick up / Drop off → Always in sight.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;

  static const int _count = 2;
  static const _bg = Color(0xFFF7F7F5);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(onboardingCompletedProvider.notifier).complete();
    context.go(RoutePaths.login);
  }

  void _back() {
    if (_index == 0) {
      context.go(RoutePaths.welcome);
      return;
    }
    _controller.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_index == _count - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            OnboardingTopBar(
              onBack: _back,
              onSkip: _finish,
              skipLabel: l10n.skip,
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _EditorialSlide(
                    asset: AssetPaths.onboardingPickup,
                    body: l10n.onb1Body,
                  ),
                  _EditorialSlide(
                    asset: AssetPaths.onboardingTracking,
                    body: l10n.onb2Body,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 4, 28, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _count; i++)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: i == _count - 1 ? 0 : 4,
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: 20,
                        height: 2,
                        decoration: BoxDecoration(
                          color: i == _index
                              ? AppColors.primary
                              : const Color(0xFFE4E4E4),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(28, 10, 28, 16 + bottom),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: ['Tajawal'],
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                  child: Text(
                    _index == _count - 1
                        ? l10n.startSending
                        : l10n.continueLabel,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shared editorial slide — texts are baked into the PNG (same quality as pickup).
class _EditorialSlide extends StatelessWidget {
  const _EditorialSlide({required this.asset, required this.body});

  final String asset;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: Image.asset(
                asset,
                fit: BoxFit.contain,
                width: double.infinity,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, __, ___) => const PickupRouteArt(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            body,
            style: const TextStyle(
              color: AppColors.grey800,
              fontSize: 15,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
