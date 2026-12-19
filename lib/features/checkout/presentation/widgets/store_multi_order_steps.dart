import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/figma_terms_box.dart';
import '../../../../shared/widgets/map_canvas.dart';
import '../../../addresses/presentation/pages/location_picker_page.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/entities/order_draft.dart';
import '../providers/checkout_providers.dart';
import 'checkout_shared_widgets.dart';

import 'saved_card_picker.dart';

part 'store_multi_confirm_step.dart';
part 'store_multi_order_leg_form.dart';
part 'store_multi_review_rows.dart';

MapPoint? _point(Place? p) =>
    p == null ? null : MapPoint(p.latitude, p.longitude);

/// Figma screens 4–5 — one order leg (drop-off + package + receiver).
class StoreMultiOrderLegStep extends ConsumerStatefulWidget {
  const StoreMultiOrderLegStep({
    super.key,
    required this.serviceId,
    required this.orderIndex,
    required this.onBack,
    this.formKey,
  });

  final int serviceId;
  final int orderIndex;
  final VoidCallback onBack;
  final GlobalKey<FormState>? formKey;

  @override
  ConsumerState<StoreMultiOrderLegStep> createState() =>
      _StoreMultiOrderLegStepState();
}
