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
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {},
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  // Hero photo — bias to bottom-right so the scooter stays fully visible
                  SizedBox(
                    height: 380 + top,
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
                    height: 56,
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
                    bottom: 36,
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
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              sliver: SliverList.list(
                children: [
                  _DeliverCard(
                    title: l10n.deliverAPackage,
                    body: l10n.deliverAPackageBody,
                    cta: l10n.deliverNow,
                    onTap: () => context.push(RoutePaths.servicePicker),
                  ),
                  const SizedBox(height: 14),
                  _LinkTile(
                    icon: Icons.inventory_2_outlined,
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
            // Full-bleed map — soft fades hide hard image borders.
            const SliverToBoxAdapter(child: _HomeRouteMap(height: 180)),
            const SliverToBoxAdapter(child: SizedBox(height: 110)),
          ],
        ),
      ),
    );
  }
}

class _HomeRouteMap extends StatelessWidget {
  const _HomeRouteMap({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    const bg = HomePage._bg;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AssetPaths.homeRouteMap,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => CustomPaint(
              painter: _RoutePainter(),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 28,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [bg, bg.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 32,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [bg, bg.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 32,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerRight,
                  end: Alignment.centerLeft,
                  colors: [bg, bg.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 36,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [bg, bg.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliverCard extends StatelessWidget {
  const _DeliverCard({
    required this.title,
    required this.body,
    required this.cta,
    required this.onTap,
  });

  final String title;
  final String body;
  final String cta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      elevation: 2,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                          color: AppColors.grey900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        body,
                        style: const TextStyle(
                          color: AppColors.grey500,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(
                  AssetPaths.homePackageBox,
                  width: 112,
                  height: 112,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.inventory_2_rounded,
                    size: 72,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                child: Text(cta),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      body,
                      style: const TextStyle(
                        color: AppColors.grey500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.primaryDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill({
    required this.label,
    required this.isArabic,
    required this.onTap,
  });

  final String label;
  final bool isArabic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: CustomPaint(
                  size: const Size(22, 15),
                  painter: isArabic ? _UaeFlagPainter() : _UkFlagPainter(),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _UaeFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final band = h / 3;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, 0, w * 0.72, band),
      Paint()..color = const Color(0xFF00732F),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, band, w * 0.72, band),
      Paint()..color = AppColors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, band * 2, w * 0.72, band),
      Paint()..color = AppColors.black,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w * 0.28, h),
      Paint()..color = const Color(0xFFC8102E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _UkFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF012169));
    final white = Paint()
      ..color = AppColors.white
      ..strokeWidth = h * 0.28
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset.zero, Offset(w, h), white);
    canvas.drawLine(Offset(w, 0), Offset(0, h), white);
    final red = Paint()
      ..color = const Color(0xFFC8102E)
      ..strokeWidth = h * 0.12
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset.zero, Offset(w, h), red);
    canvas.drawLine(Offset(w, 0), Offset(0, h), red);
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w * 0.22, height: h),
      Paint()..color = AppColors.white,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h * 0.28),
      Paint()..color = AppColors.white,
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w * 0.12, height: h),
      Paint()..color = const Color(0xFFC8102E),
    );
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h / 2), width: w, height: h * 0.14),
      Paint()..color = const Color(0xFFC8102E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final label = badgeCount > 99 ? '99+' : '$badgeCount';
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey800),
              if (badgeCount > 0)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.white, width: 1.5),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final pathPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final dashPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final path = Path()
      ..moveTo(20, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.1,
        size.width * 0.55,
        size.height * 0.55,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.95,
        size.width - 24,
        size.height * 0.35,
      );
    canvas.drawPath(path, pathPaint);

    // Start / end pins
    final pin = Paint()..color = AppColors.primary;
    canvas.drawCircle(Offset(24, size.height * 0.7), 7, pin);
    canvas.drawCircle(Offset(size.width - 24, size.height * 0.35), 7, pin);

    // Dashed lead-in
    for (var i = 0; i < 5; i++) {
      final x = 8.0 + i * 8;
      canvas.drawLine(
        Offset(x, size.height * 0.78),
        Offset(x + 4, size.height * 0.76),
        dashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
