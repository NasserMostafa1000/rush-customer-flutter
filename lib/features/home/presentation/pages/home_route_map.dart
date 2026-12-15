part of 'home_page.dart';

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
            // Top of the art: its bottom edge has a baked-in shadow.
            alignment: Alignment.topCenter,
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
            height: 90,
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
    // Figma: text + pill button on one side, the box on the other.
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12 * s),
        border: Border.all(color: AppColors.grey200),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsetsDirectional.fromSTEB(10 * s, 8 * s, 6 * s, 8 * s),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5 * s,
                    color: AppColors.grey900,
                  ),
                ),
                SizedBox(height: 4 * s),
                Text(
                  body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.grey500,
                    fontSize: 6.2 * s,
                    height: 1.45,
                  ),
                ),
                SizedBox(height: 10 * s),
                SizedBox(
                  width: double.infinity,
                  height: 20 * s,
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10 * s),
                      ),
                      textStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 7.5 * s,
                      ),
                    ),
                    child: Text(cta),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10 * s),
          Image.asset(
            AssetPaths.homePackageBox,
            width: 74 * s,
            height: 74 * s,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => Icon(
              Icons.inventory_2_rounded,
              size: 56 * s,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.scale,
    required this.icon,
    this.image,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final double scale;
  final IconData icon;

  /// Figma icon artwork; falls back to [icon].
  final String? image;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    // Figma: white card, plain green icon, arrow in a soft circle.
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8 * s),
        side: const BorderSide(color: AppColors.grey200),
      ),
      elevation: 3,
      shadowColor: AppColors.black.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8 * s),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12 * s),
          child: Row(
            children: [
              if (image != null)
                Image.asset(
                  image!,
                  width: 22 * s,
                  height: 22 * s,
                  errorBuilder: (_, __, ___) =>
                      Icon(icon, color: AppColors.primary, size: 20 * s),
                )
              else
                Icon(icon, color: AppColors.primary, size: 20 * s),
              SizedBox(width: 14 * s),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 11 * s,
                        color: AppColors.grey900,
                      ),
                    ),
                    SizedBox(height: 3 * s),
                    Text(
                      body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.grey500,
                        fontSize: 7.5 * s,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 18 * s,
                height: 18 * s,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_back_rounded
                      : Icons.arrow_forward_rounded,
                  size: 10 * s,
                  color: AppColors.grey900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
