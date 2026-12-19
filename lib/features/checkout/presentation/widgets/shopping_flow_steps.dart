import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../../shared/widgets/ai_assistant_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/figma_choice.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../../shared/widgets/figma_terms_box.dart';
import '../../../../shared/widgets/map_canvas.dart';
import '../../../../shared/widgets/photo_upload_box.dart';
import '../../../addresses/domain/entities/saved_address.dart';
import '../../../addresses/presentation/pages/location_picker_page.dart';
import '../../../addresses/presentation/providers/addresses_providers.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/usecases/calculate_price.dart';
import '../providers/checkout_providers.dart';
import 'checkout_shared_widgets.dart';

import 'saved_card_picker.dart';

part 'package_confirm_route_step.dart';
part 'package_review_sheets.dart';
part 'package_review_step.dart';
part 'pickup_place_sheet.dart';
part 'shopping_confirm_route_step.dart';
part 'shopping_dropoff_form.dart';
part 'shopping_form_widgets.dart';
part 'shopping_package_notes_form.dart';
part 'shopping_pickup_form.dart';
part 'shopping_review_logic.dart';
part 'shopping_review_rows.dart';
part 'shopping_review_step.dart';
part 'shopping_route_widgets.dart';

/// Figma screen 3 — store / request / paid / value / invoice.
class ShoppingDetailsStep extends ConsumerWidget {
  const ShoppingDetailsStep({
    super.key,
    required this.serviceId,
    required this.formKey,
    this.onBack,
  });

  final int serviceId;
  final GlobalKey<FormState> formKey;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);
    final stop = draft.stops.first;

    final labelStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w800,
      color: AppColors.black,
    );
    final starStyle = context.textTheme.titleSmall?.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.w800,
    );

    return Form(
      key: formKey,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _ShoppingHero(
            title: l10n.personalShoppingTitle,
            subtitle: l10n.personalShoppingBody,
            onBack: onBack,
          ),
          Transform.translate(
            offset: const Offset(0, -18),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.storefront_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: l10n.storeName,
                                    style: labelStyle,
                                  ),
                                  TextSpan(text: '*', style: starStyle),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      AppTextField(
                        required: true,
                        hint: l10n.storeNameHint,
                        initialValue: stop.storeName,
                        onChanged: (v) => notifier.setStop(
                          0,
                          draft.stops.first.copyWith(storeName: v),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: l10n.shoppingRequest,
                              style: labelStyle,
                            ),
                            TextSpan(text: '*', style: starStyle),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppTextField(
                        required: true,
                        hint: l10n.shoppingHint,
                        maxLines: 4,
                        initialValue: stop.details,
                        onChanged: (v) => notifier.setStop(
                          0,
                          draft.stops.first.copyWith(details: v),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(l10n.orderAlreadyPaidQuestion, style: labelStyle),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _PaidChoice(
                              label: l10n.alreadyPaid,
                              selected: draft.alreadyPaid,
                              onTap: () => notifier
                                  .update((d) => d.copyWith(alreadyPaid: true)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _PaidChoice(
                              label: l10n.notPaid,
                              selected: !draft.alreadyPaid,
                              onTap: () => notifier.update(
                                (d) => d.copyWith(alreadyPaid: false),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: l10n.expectedValue,
                              style: labelStyle,
                            ),
                            TextSpan(text: '*', style: starStyle),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppTextField(
                        required: !draft.alreadyPaid,
                        hint: l10n.expectedValueHint,
                        initialValue: draft.expectedValue?.toStringAsFixed(0),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                        ],
                        onChanged: (v) => notifier.update(
                          (d) => v.isEmpty
                              ? d.copyWith(clearExpectedValue: true)
                              : d.copyWith(
                                  expectedValue: double.tryParse(v),
                                ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: l10n.invoicePhoto,
                              style: labelStyle,
                            ),
                            TextSpan(
                              text: ' ${l10n.invoiceOptional}',
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.grey500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      PhotoUploadBox(
                        photoPath: draft.invoicePhotoPath,
                        onPicked: (path) => notifier.update(
                          (d) => d.copyWith(
                            invoicePhotoPath: path,
                            clearInvoice: path == null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma screen 4 — map + pickup + notes + sender.
class ShoppingPickupStep extends ConsumerStatefulWidget {
  const ShoppingPickupStep({
    super.key,
    required this.serviceId,
    required this.formKey,
    required this.onBack,
  });

  final int serviceId;
  final GlobalKey<FormState>? formKey;
  final VoidCallback onBack;

  @override
  ConsumerState<ShoppingPickupStep> createState() => _ShoppingPickupStepState();
}
