import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_asset_icon.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/photo_upload_box.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/usecases/calculate_price.dart';
import '../providers/checkout_providers.dart';

part 'details_contact_widgets.dart';
part 'details_step_sections.dart';
part 'review_cost_summary.dart';
part 'review_step_state.dart';

String? _phoneValidator(BuildContext context, String? v) =>
    Formatters.isValidUaeMobile(v ?? '') ? null : context.l10n.invalidPhone;

/// Step 3 — contacts, package / shopping details, notes and preferences.
class DetailsStep extends ConsumerWidget {
  const DetailsStep({
    super.key,
    required this.serviceId,
    required this.formKey,
    this.onBack,
  });

  final int serviceId;
  final GlobalKey<FormState> formKey;

  /// When set (shopping Frame 52-3), shows the green hero with back control.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);
    final isPackage = draft.kind == ServiceKind.sendPackage ||
        draft.kind == ServiceKind.receivePackage;

    // Personal shopping details page (Figma Frame 52-3): hero + store form.
    if (draft.isShopping) {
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
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children:
                          _shoppingSection(context, draft, notifier, l10n),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (isPackage) ...[
            _ContactCard(
              title: l10n.senderDetails,
              icon: Icons.outbox_rounded,
              name: draft.senderName,
              phone: draft.senderPhone,
              onName: (v) => notifier.update((d) => d.copyWith(senderName: v)),
              onPhone: (v) =>
                  notifier.update((d) => d.copyWith(senderPhone: v)),
            ),
            const SizedBox(height: 16),
          ],
          _ContactCard(
            title: l10n.receiverDetails,
            icon: Icons.move_to_inbox_rounded,
            name: draft.receiverName,
            phone: draft.receiverPhone,
            onName: (v) => notifier.update((d) => d.copyWith(receiverName: v)),
            onPhone: (v) =>
                notifier.update((d) => d.copyWith(receiverPhone: v)),
          ),
          const SizedBox(height: 24),
          if (isPackage) ..._packageSection(context, draft, notifier, l10n),
          if (draft.isMultiStop)
            ..._multiSection(context, draft, notifier, l10n),
          if (isPackage) ...[
            const SizedBox(height: 8),
            Text(
              l10n.deliveryPreferenceOptional,
              style: context.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: DeliveryPreference.values.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final p = DeliveryPreference.values[i];
                  final selected = draft.preference == p;
                  return SizedBox(
                    width: 96,
                    child: Material(
                      color: selected ? AppColors.primary : AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () =>
                            notifier.update((d) => d.copyWith(preference: p)),
                        child: Ink(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary,
                              width: selected ? 0 : 1.2,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                            child: Column(
                              children: [
                                Icon(
                                  _prefIcon(p),
                                  size: 26,
                                  color: selected
                                      ? AppColors.white
                                      : AppColors.primary,
                                ),
                                const SizedBox(height: 8),
                                Expanded(
                                  child: Text(
                                    _prefLabel(l10n, p),
                                    textAlign: TextAlign.center,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        context.textTheme.labelSmall?.copyWith(
                                      color: selected
                                          ? AppColors.white
                                          : AppColors.grey800,
                                      fontWeight: FontWeight.w600,
                                      height: 1.15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppTextField(
            label: l10n.deliveryNotes,
            hint: l10n.notesHint,
            initialValue: draft.notes,
            maxLines: 3,
            maxLength: 200,
            onChanged: (v) => notifier.update((d) => d.copyWith(notes: v)),
          ),
          if (isPackage) ...[
            const SizedBox(height: 6),
            Text(
              l10n.sealPackageHint,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.grey500,
              ),
            ),
            const SizedBox(height: 14),
            Material(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
              child: CheckboxListTile(
                value: draft.termsAccepted,
                onChanged: (v) => notifier
                    .update((d) => d.copyWith(termsAccepted: v ?? false)),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: const EdgeInsetsDirectional.only(end: 12),
                title: Text(
                  l10n.agreePackageTerms,
                  style: context.textTheme.bodySmall,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _prefLabel(AppLocalizations l10n, DeliveryPreference p) =>
      switch (p) {
        DeliveryPreference.callOnArrival => l10n.prefCallArrival,
        DeliveryPreference.dontKnock => l10n.prefDontKnock,
        DeliveryPreference.leaveAtReception => l10n.prefReception,
        DeliveryPreference.ringBell => l10n.prefRingBell,
      };

  static IconData _prefIcon(DeliveryPreference p) => switch (p) {
        DeliveryPreference.callOnArrival => Icons.phone_in_talk_outlined,
        DeliveryPreference.dontKnock => Icons.notifications_off_outlined,
        DeliveryPreference.leaveAtReception => Icons.notifications_outlined,
        DeliveryPreference.ringBell => Icons.notifications_active_outlined,
      };
}
