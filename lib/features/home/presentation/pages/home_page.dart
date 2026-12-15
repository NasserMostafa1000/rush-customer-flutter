import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../profile/presentation/providers/language_actions.dart';

part 'home_header_widgets.dart';
part 'home_route_map.dart';

/// Home — Figma Home (hero + Deliver / Track / History).
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _bg = Color(0xFFF7F7F5);
  static const _headlineGreen = Color(0xFF6B9608);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unread = ref.watch(unreadNotificationsCountProvider);
    final isAr = ref.watch(localeProvider).languageCode == 'ar';
    final top = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: _bg,
      body: Stack(
        children: [
          // Figma: the route map fills the bottom of the page behind the cards.
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _HomeRouteMap(height: 300),
          ),
          RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {},
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Hero photo — bias to bottom-right so the scooter stays fully visible
                      SizedBox(
                        height: 330 + top,
                        width: double.infinity,
                        child: Image.asset(
                          AssetPaths.homeHeroScooter,
                          fit: BoxFit.cover,
                          alignment: const Alignment(0.45, 0.2),
                          filterQuality: FilterQuality.high,
                          gaplessPlayback: true,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.primarySoft,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.two_wheeler_rounded,
                              size: 72,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      // Light fade into content (keep scooter sharp — avoid heavy blur wash)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 120,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                _bg.withValues(alpha: 0),
                                _bg.withValues(alpha: 0.85),
                                _bg,
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Top chrome
                      Positioned(
                        top: top + 8,
                        left: 16,
                        right: 16,
                        child: Row(
                          children: [
                            Image.asset(
                              AssetPaths.logoWordmark,
                              height: 34,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Text(
                                'RUSH',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.primary,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            const Spacer(),
                            _LangPill(
                              label: isAr ? 'Ar' : l10n.langEnglishShort,
                              isArabic: isAr,
                              onTap: () {
                                final next = isAr ? 'en' : 'ar';
                                changeAppLanguage(ref, next);
                              },
                            ),
                            const SizedBox(width: 8),
                            _CircleAction(
                              icon: Icons.headset_mic_outlined,
                              onTap: () => context.push(RoutePaths.support),
                            ),
                            const SizedBox(width: 8),
                            _CircleAction(
                              icon: Icons.notifications_none_rounded,
                              badgeCount: unread,
                              onTap: () =>
                                  context.push(RoutePaths.notifications),
                            ),
                          ],
                        ),
                      ),
                      // Headline over hero (left — Figma keeps photo clear on the right)
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 70,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${l10n.homeFastSafe}\n',
                                style: const TextStyle(
                                  color: AppColors.grey900,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 34,
                                  height: 1.1,
                                ),
                              ),
                              TextSpan(
                                text: l10n.homeAnywhere,
                                style: const TextStyle(
                                  color: _headlineGreen,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 34,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  sliver: SliverList.list(
                    children: [
                      // Cards sit over the bottom of the hero, as in Figma.
                      _DeliverCard(
                        title: l10n.deliverAPackage,
                        body: l10n.deliverAPackageBody,
                        cta: l10n.deliverNow,
                        onTap: () => context.push(RoutePaths.servicePicker),
                      ),
                      const SizedBox(height: 16),
                      _LinkTile(
                        icon: Icons.local_shipping_outlined,
                        title: l10n.trackPackage,
                        body: l10n.trackPackageBody,
                        onTap: () => context.go(RoutePaths.orders),
                      ),
                      const SizedBox(height: 12),
                      _LinkTile(
                        icon: Icons.history_rounded,
                        title: l10n.deliveryHistory,
                        body: l10n.deliveryHistoryBody,
                        onTap: () => context.go(RoutePaths.orders),
                      ),
                    ],
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 150)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
