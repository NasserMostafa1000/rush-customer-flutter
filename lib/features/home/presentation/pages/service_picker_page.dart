import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../providers/home_providers.dart';


/// Frame 94 — large Send / Receive / Personal Shopping cards.
class ServicePickerPage extends ConsumerStatefulWidget {
  const ServicePickerPage({super.key});

  @override
  ConsumerState<ServicePickerPage> createState() => _ServicePickerPageState();
}

/// Figma crop of a product image inside its slot (fractions of the slot).
class _Crop {
  const _Crop(this.w, this.h, this.left, this.top);
  final double w;
  final double h;
  final double left;
  final double top;
}

class _ServiceOption {
  const _ServiceOption({
    required this.kind,
    required this.title,
    required this.body,
    required this.image,
    required this.size,
    required this.crop,
  });

  final ServiceKind kind;
  final String title;
  final String body;
  final String image;
  final Size size;
  final _Crop crop;
}

class _ServicePickerPageState extends ConsumerState<ServicePickerPage> {
  ServiceKind _selected = ServiceKind.sendPackage;

  @override
  void initState() {
    super.initState();
    // Warm catalog so create-order opens without waiting on the network.
    Future.microtask(() {
      ref.read(servicesProvider);
      ref.read(transportationsProvider);
    });
  }

  List<_ServiceOption> _options(AppLocalizations l10n) => [
        _ServiceOption(
          kind: ServiceKind.sendPackage,
          title: l10n.sendPackageTitle,
          body: l10n.sendPackageBody,
          image: 'assets/figma/home_box.png',
          size: const Size(90, 71),
          crop: const _Crop(1.4964, 1.1641, -0.2485, -0.0937),
        ),
        _ServiceOption(
          kind: ServiceKind.receivePackage,
          title: l10n.receivePackageTitle,
          body: l10n.receivePackageBody,
          image: 'assets/figma/receive_box.png',
          size: const Size(90, 71),
          crop: const _Crop(1.2479, 0.9708, -0.1222, 0.0049),
        ),
        _ServiceOption(
          kind: ServiceKind.personalShopping,
          title: l10n.personalShoppingTitle,
          body: l10n.personalShoppingBody,
          image: 'assets/figma/shopping_bag.png',
          size: const Size(90, 84),
          crop: const _Crop(1.0068, 0.9996, -0.0034, -0.0017),
        ),
      ];

  /// Figma Frame 94 (289:1893): photo background, 40px back / support /
  /// bell, three 110px cards 24 apart, 56px Continue 51 from the bottom.
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = _options(l10n);
    final unread = ref.watch(unreadNotificationsCountProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/figma/services_bg.png',
              fit: BoxFit.cover,
              filterQuality: FilterQuality.high,
              gaplessPlayback: true,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      FigmaRoundIcon(
                        asset: FigmaIcons.arrowLeft,
                        flipInRtl: true,
                        onTap: () => context.pop(),
                      ),
                      const Spacer(),
                      FigmaHeaderActions(unread: unread),
                    ],
                  ),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final o in options) ...[
                              _ServiceOptionCard(
                                option: o,
                                selected: _selected == o.kind,
                                onTap: () => setState(() => _selected = o.kind),
                              ),
                              if (o != options.last) const SizedBox(height: 24),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => context.push(
                        RoutePaths.createOrderPath(_selected.id),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(65),
                        ),
                        textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: ['Tajawal'],
                          fontWeight: FontWeight.w500,
                          fontSize: 20,
                          letterSpacing: 0.1,
                        ),
                      ),
                      child: Text(l10n.continueLabel),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma 291:1967: 110 tall, radius 12, #E5E7E2 border, product art 90 wide,
/// title 16 semibold, body 13 medium #898989, 32px #F5FFE3 arrow.
class _ServiceOptionCard extends StatelessWidget {
  const _ServiceOptionCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final _ServiceOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final sz = option.size;
    final c = option.crop;
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.primary : const Color(0xFFE5E7E2),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 110,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 10, end: 15),
            child: Row(
              children: [
                SizedBox(
                  width: sz.width,
                  height: sz.height,
                  child: ClipRect(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: c.left * sz.width,
                          top: c.top * sz.height,
                          width: c.w * sz.width,
                          height: c.h * sz.height,
                          child: Image.asset(
                            option.image,
                            fit: BoxFit.fill,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title,
                        style: const TextStyle(
                          color: AppColors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          height: 1,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        option.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF898989),
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                          height: 1.4,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5FFE3),
                    shape: BoxShape.circle,
                  ),
                  child: Transform.flip(
                    flipX: rtl,
                    child: SvgPicture.asset(
                      FigmaIcons.arrowRight,
                      width: 24,
                      height: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
