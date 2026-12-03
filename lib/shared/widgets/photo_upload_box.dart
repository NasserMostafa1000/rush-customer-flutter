import 'dart:io';

import 'package:flutter/material.dart';

import '../../core/extensions/context_extensions.dart';
import '../../core/helpers/image_pick_helper.dart';
import '../../core/theme/app_colors.dart';

/// Dashed box that picks a real photo and shows it; tap again to replace it.
class PhotoUploadBox extends StatelessWidget {
  const PhotoUploadBox({
    super.key,
    required this.photoPath,
    required this.onPicked,
  });

  final String? photoPath;

  /// Receives the new photo path, or `null` when the photo is removed.
  final ValueChanged<String?> onPicked;

  static const _radius = 16.0;

  Future<void> _pick(BuildContext context) async {
    try {
      final photo = await pickPhoto(context);
      if (photo != null && context.mounted) onPicked(photo.path);
    } on Object catch (_) {
      // Camera / gallery unavailable or permission denied.
      if (context.mounted) {
        context.showSnackBar(context.l10n.photoPickFailed, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = photoPath;
    return Material(
      color: AppColors.primarySoft.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(_radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _pick(context),
        child: CustomPaint(
          foregroundPainter: _DashedBorderPainter(
            color: AppColors.primary.withValues(alpha: 0.55),
            radius: _radius,
          ),
          child: SizedBox(
            width: double.infinity,
            height: 120,
            child: path == null ? _empty(context) : _preview(context, path),
          ),
        ),
      ),
    );
  }

  Widget _preview(BuildContext context, String path) {
    final l10n = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(
          File(path),
          fit: BoxFit.cover,
          semanticLabel: l10n.fileAttached,
        ),
        PositionedDirectional(
          top: 8,
          end: 8,
          child: IconButton.filled(
            tooltip: l10n.delete,
            onPressed: () => onPicked(null),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
    );
  }

  Widget _empty(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.add_photo_alternate_outlined,
          color: AppColors.primary,
          size: 32,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.uploadPhoto,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.uploadFileFormats,
          style: context.textTheme.bodySmall?.copyWith(
            color: AppColors.grey500,
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      Radius.circular(radius),
    );
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
