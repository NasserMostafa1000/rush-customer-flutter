import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';

/// First customer screen — matches Figma Welcome + provided brand assets.
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  static const _bg = Color(0xFFF7F7F5);
  static const _headlineGreen = Color(0xFF3F5A05);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(28, 18, 28, 18 + bottom),
          child: Column(
            children: [
              // 1) Brand mark (user asset)
              Image.asset(
                AssetPaths.logoWordmark,
                height: 52,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
              const SizedBox(height: 26),

              // 2) Headline — whole line in deep green (Figma)
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    color: _headlineGreen,
                    fontWeight: FontWeight.w800,
                    fontSize: 30,
                    height: 1.15,
                  ),
                  children: [
                    TextSpan(text: l10n.welcomeTo),
                    TextSpan(
                      text: l10n.welcomeBrand,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),

              // 3) Supporting copy
              Text(
                l10n.welcomeBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF8A8A8A),
                  fontSize: 15,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),

              // 4) Hero illustration (user Frame_79 asset) — full art, no crop box
              Expanded(
                child: Image.asset(
                  AssetPaths.welcomeHero,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.two_wheeler_rounded,
                    size: 96,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 5) Continue
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () => context.go(RoutePaths.onboarding),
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
                  child: Text(l10n.continueLabel),
                ),
              ),
              const SizedBox(height: 12),

              // 6) Sign in
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton(
                  onPressed: () => context.go(RoutePaths.login),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _headlineGreen,
                    backgroundColor: AppColors.white,
                    side: const BorderSide(color: Color(0xFFD5D5D5), width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: ['Tajawal'],
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  child: Text(l10n.signIn),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
