part of 'home_page.dart';

/// Figma 579:996: 86 × 40 white pill · flag 20 · "En" 16 medium · chevron.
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(39),
        side: const BorderSide(color: Color(0xFFE5E7E2)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(39),
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: isArabic
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: const CustomPaint(painter: _UaeFlagPainter()),
                        )
                      : SvgPicture.asset(FigmaIcons.flagEn),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(width: 8),
                SvgPicture.asset(FigmaIcons.chevronDown, width: 12, height: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Arabic has no flag in the Figma file; the UAE flag sits in the same slot.
class _UaeFlagPainter extends CustomPainter {
  const _UaeFlagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height * 0.7;
    final dy = (size.height - h) / 2;
    final band = h / 3;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, dy, w * 0.72, band),
      Paint()..color = const Color(0xFF00732F),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, dy + band, w * 0.72, band),
      Paint()..color = AppColors.white,
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.28, dy + band * 2, w * 0.72, band),
      Paint()..color = AppColors.black,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, dy, w * 0.28, h),
      Paint()..color = const Color(0xFFC8102E),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Figma 287:1831: 140 tall, radius 20, title 18 semibold, body 10,
/// 192 × 30 "Deliver Now" pill, 113 × 89 box image.
class _DeliverCard extends StatelessWidget {
  const _DeliverCard({
    required this.scale,
    required this.title,
    required this.body,
    required this.cta,
    required this.onTap,
  });

  final double scale;
  final String title;
  final String body;
  final String cta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE5E7E2)),
      ),
      shadowColor: const Color(0x40000000),
      elevation: 0.5,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 140 * s,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 15 * s),
            child: Row(
              children: [
                SizedBox(
                  width: 192 * s,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.black,
                          fontWeight: FontWeight.w600,
                          fontSize: 18 * s,
                          height: 16 / 18,
                          letterSpacing: 0.1,
                        ),
                      ),
                      SizedBox(height: 6 * s),
                      Text(
                        body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: const Color(0xFF898989),
                          fontWeight: FontWeight.w600,
                          fontSize: 10 * s,
                          height: 1.6,
                          letterSpacing: 0.1,
                        ),
                      ),
                      SizedBox(height: 16 * s),
                      Container(
                        width: 192 * s,
                        height: 30 * s,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(65),
                        ),
                        child: Text(
                          cta,
                          style: TextStyle(
                            color: AppColors.white,
                            fontWeight: FontWeight.w500,
                            fontSize: 12 * s,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 113 * s,
                  height: 89 * s,
                  child: ClipRect(
                    child: OverflowBox(
                      maxWidth: 113 * s * 1.4455,
                      maxHeight: 89 * s * 1.2584,
                      alignment: const Alignment(-0.0, -0.05),
                      child: Image.asset(
                        'assets/figma/home_box.png',
                        width: 113 * s * 1.4455,
                        height: 89 * s * 1.2584,
                        fit: BoxFit.fill,
                        filterQuality: FilterQuality.high,
                      ),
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

/// Figma 287:1844: 80 tall, radius 10, 40px icon, title 16 medium,
/// body 12, 32px #F5FFE3 arrow circle.
class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.scale,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final double scale;
  final String icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0xFFE5E7E2)),
      ),
      shadowColor: const Color(0x40000000),
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 80 * s,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16 * s),
            child: Row(
              children: [
                SvgPicture.asset(icon, width: 40 * s, height: 40 * s),
                SizedBox(width: 16 * s),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: 16 * s,
                          height: 23 / 16,
                          letterSpacing: 0.1,
                        ),
                      ),
                      Text(
                        body,
                        style: TextStyle(
                          color: const Color(0xFF898989),
                          fontSize: 12 * s,
                          height: 23 / 12,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32 * s,
                  height: 32 * s,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5FFE3),
                    shape: BoxShape.circle,
                  ),
                  child: Transform.flip(
                    flipX: rtl,
                    child: SvgPicture.asset(
                      FigmaIcons.arrowRight,
                      width: 24 * s,
                      height: 24 * s,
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
