import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';
import 'figma_icons.dart';

/// Figma section heading: 16 medium title, 12 medium #898989 hint, gap 4.
class FigmaSectionTitle extends StatelessWidget {
  const FigmaSectionTitle({super.key, required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.black,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            height: 1,
            letterSpacing: 0.1,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(
              color: Color(0xFF898989),
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 16 / 12,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ],
    );
  }
}

/// Figma choice card (97:729): 116 tall, radius 10, 1.5px border, art,
/// 14 semibold title, 10 medium #898989 body, 20px radio top-end.
class FigmaChoiceCard extends StatelessWidget {
  const FigmaChoiceCard({
    super.key,
    required this.selected,
    required this.art,
    required this.title,
    required this.body,
    required this.onTap,
    this.height = 116,
    this.selectedFill = const Color(0xFFF5FAEE),
    this.selectedBorder = const Color(0xFF65A30D),
  });

  /// Store screens keep a white card with a #6B9608 border when selected.
  final Color selectedFill;
  final Color selectedBorder;
  final bool selected;
  final Widget art;
  final String title;
  final String body;
  final VoidCallback onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? selectedFill : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? selectedBorder : const Color(0xFFE5E7E2),
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      art,
                      const SizedBox(height: 4),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 16 / 14,
                          letterSpacing: 0.1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        body,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF898989),
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              PositionedDirectional(
                top: 6.5,
                end: 6,
                child: SvgPicture.asset(
                  selected
                      ? 'assets/figma/radio_on.svg'
                      : 'assets/figma/radio_empty.svg',
                  width: 20,
                  height: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma vehicle art: motorcycle 73 × 40 (mirrored), car 91 × 40.
class FigmaVehicleArt extends StatelessWidget {
  const FigmaVehicleArt({super.key, required this.car});

  final bool car;

  @override
  Widget build(BuildContext context) {
    // Crop of the image inside its slot, from the Figma frame.
    final w = car ? 91.0 : 73.0;
    const h = 40.0;
    final img = Image.asset(
      car ? 'assets/figma/car.png' : 'assets/figma/motorcycle.png',
      fit: BoxFit.fill,
      filterQuality: FilterQuality.high,
    );
    final slot = SizedBox(
      width: w,
      height: h,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (car)
              Positioned(
                left: -0.0034 * w,
                top: -0.102 * h,
                width: 1.0068 * w,
                height: 1.2245 * h,
                child: img,
              )
            else
              Positioned(
                left: 0.0574 * w,
                top: 0,
                width: 0.8304 * w,
                height: 1.0099 * h,
                child: img,
              ),
          ],
        ),
      ),
    );
    return car ? slot : Transform.flip(flipX: true, child: slot);
  }
}

/// Figma Delivery Preference row (480:5889): four equal 82px cards, radius
/// 12, #6B9608 border; the selected one is filled green with white content.
class FigmaPreferenceRow<T> extends StatelessWidget {
  const FigmaPreferenceRow({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.icon,
    required this.onSelect,
  });

  final List<T> values;
  final T? selected;
  final String Function(T) label;
  final String Function(T) icon;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, v) in values.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _card(v, v == selected)),
        ],
      ],
    );
  }

  Widget _card(T v, bool on) {
    final color = on ? AppColors.white : const Color(0xFF171717);
    return Material(
      color: on ? AppColors.primary : AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.primary),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onSelect(v),
        child: SizedBox(
          height: 82,
          child: Center(
            child: Padding(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvgPicture.asset(
                    icon(v),
                    width: 20,
                    height: 20,
                    colorFilter: ColorFilter.mode(
                      on ? AppColors.white : AppColors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label(v),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 20 / 12,
                      letterSpacing: -0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma preference icons, in [DeliveryPreference] order.
const figmaPreferenceIcons = [
  'assets/figma/pref_call.svg',
  'assets/figma/pref_no_knock.svg',
  'assets/figma/pref_reception.svg',
  'assets/figma/pref_bell.svg',
];

/// Figma flow step page: light header (back, support, bell, "N of 7 · Step",
/// 24 w600 title, 13 subtitle) over a white sheet with radius 10 and an
/// #E5E7E2 top border.
class FigmaStepScaffold extends StatelessWidget {
  const FigmaStepScaffold({
    super.key,
    required this.onBack,
    required this.stepLabel,
    required this.title,
    required this.subtitle,
    required this.children,
    this.handle = false,
    this.headerTrailing,
  });

  final VoidCallback onBack;
  final String stepLabel;
  final String title;
  final String subtitle;
  final List<Widget> children;
  final bool handle;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return FigmaFlowBackground(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding:
                EdgeInsets.fromLTRB(20, top + 8 < 50 ? 50 : top + 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FigmaRoundIcon(
                      asset: FigmaIcons.arrowLeft,
                      flipInRtl: true,
                      onTap: onBack,
                    ),
                    const Spacer(),
                    if (headerTrailing != null) headerTrailing!,
                    const FigmaHeaderActions(),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  stepLabel,
                  style: const TextStyle(
                    color: Color(0xFF245501),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    height: 29 / 24,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF737373),
                    fontSize: 13,
                    height: 20 / 13,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Material(
              color: AppColors.white,
              clipBehavior: Clip.antiAlias,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
                side: BorderSide(color: Color(0xFFE5E7E2)),
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, handle ? 10 : 23, 20, 24),
                children: [
                  if (handle) ...[
                    Center(
                      child: Container(
                        width: 60,
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFFA4A4A4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  ...children,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma review section heading: 16 w500 title with underlined 13 "Edit".
class FigmaEditHeading extends StatelessWidget {
  const FigmaEditHeading({
    super.key,
    required this.title,
    required this.editLabel,
    required this.onEdit,
  });

  final String title;
  final String editLabel;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.black,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              height: 20 / 16,
            ),
          ),
        ),
        if (onEdit != null)
          InkWell(
            onTap: onEdit,
            child: Text(
              editLabel,
              style: const TextStyle(
                color: Color(0xFF245501),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                decoration: TextDecoration.underline,
                decorationColor: Color(0xFF245501),
              ),
            ),
          ),
      ],
    );
  }
}

/// Figma account/preferences list item (161:2485): 14 w500 title, optional
/// 12 #737373 subtitle, 20px SVG icon, 13 vertical padding, bottom border.
class FigmaListRow extends StatelessWidget {
  const FigmaListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.border = true,
  });

  final String title;
  final String? subtitle;
  final String? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          border: border
              ? const Border(bottom: BorderSide(color: Color(0xFFE5E7E2)))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: destructive
                          ? const Color(0xFFFF383C)
                          : const Color(0xFF171717),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: Color(0xFF737373),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (trailing != null) trailing!,
            if (icon != null) SvgPicture.asset(icon!, width: 20, height: 20),
          ],
        ),
      ),
    );
  }
}

/// Figma account screen: #F8FBF6 header (padding 20/40) with the shared
/// chrome, then white content.
class FigmaHeaderPage extends StatelessWidget {
  const FigmaHeaderPage({
    super.key,
    required this.header,
    required this.children,
    this.padding = const EdgeInsets.fromLTRB(20, 40, 20, 40),
  });

  final Widget header;
  final List<Widget> children;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ColoredBox(
      color: AppColors.white,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: const Color(0xFFF8FBF6),
            padding:
                EdgeInsets.fromLTRB(20, top + 8 < 40 ? 40 : top + 8, 20, 40),
            child: header,
          ),
          Padding(
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma flow canvas: the soft green gradient image behind the step header
/// (crop 138.47% × 113.62%, offset −27.18% / −6.75% of the 390 × 844 frame).
class FigmaFlowBackground extends StatelessWidget {
  const FigmaFlowBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.maxHeight.isFinite
            ? box.maxHeight
            : MediaQuery.sizeOf(context).height;
        return ColoredBox(
          color: const Color(0xFFF8FBF6),
          child: Stack(
            children: [
              Positioned(
                left: -0.2718 * w,
                top: -0.0675 * h,
                width: 1.3847 * w,
                height: 1.1362 * h,
                child: Image.asset(
                  'assets/figma/flow_bg.png',
                  fit: BoxFit.fill,
                ),
              ),
              Positioned.fill(child: child),
            ],
          ),
        );
      },
    );
  }
}
