import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_asset_icon.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/rush_card.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/usecases/calculate_price.dart';
import '../providers/checkout_providers.dart';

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
              onPhone: (v) => notifier.update((d) => d.copyWith(senderPhone: v)),
            ),
            const SizedBox(height: 16),
          ],
          _ContactCard(
            title: l10n.receiverDetails,
            icon: Icons.move_to_inbox_rounded,
            name: draft.receiverName,
            phone: draft.receiverPhone,
            onName: (v) => notifier.update((d) => d.copyWith(receiverName: v)),
            onPhone: (v) => notifier.update((d) => d.copyWith(receiverPhone: v)),
          ),
          const SizedBox(height: 24),
          if (isPackage) ..._packageSection(context, draft, notifier, l10n),
          if (draft.isMultiStop) ..._multiSection(context, draft, notifier, l10n),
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
                        onTap: () => notifier
                            .update((d) => d.copyWith(preference: p)),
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
                                    style: context.textTheme.labelSmall?.copyWith(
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

  List<Widget> _packageSection(
    BuildContext context,
    OrderDraft draft,
    OrderDraftNotifier notifier,
    AppLocalizations l10n,
  ) {
    return [
      Text(
        l10n.packageStepTitle,
        style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(
        l10n.packageStepSubtitle,
        style: context.textTheme.bodyMedium?.copyWith(color: AppColors.grey500),
      ),
      const SizedBox(height: 16),
      AppTextField(
        label: l10n.whatsInsideRequired,
        required: true,
        initialValue: draft.stops.first.details,
        onChanged: (v) =>
            notifier.setStop(0, draft.stops.first.copyWith(details: v)),
      ),
      const SizedBox(height: 8),
    ];
  }

  List<Widget> _shoppingSection(
    BuildContext context,
    OrderDraft draft,
    OrderDraftNotifier notifier,
    AppLocalizations l10n,
  ) {
    final stop = draft.stops.first;
    final labelStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w800,
      color: AppColors.grey900,
    );
    final starStyle = context.textTheme.titleSmall?.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.w800,
    );

    return [
      Row(
        children: [
          const Icon(Icons.storefront_rounded, color: AppColors.primary, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.storeName, style: labelStyle),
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
        onChanged: (v) =>
            notifier.setStop(0, draft.stops.first.copyWith(storeName: v)),
      ),
      const SizedBox(height: 18),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: l10n.shoppingRequest, style: labelStyle),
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
        onChanged: (v) =>
            notifier.setStop(0, draft.stops.first.copyWith(details: v)),
      ),
      const SizedBox(height: 18),
      Text(l10n.orderAlreadyPaidQuestion, style: labelStyle),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: _PaidChoiceChip(
              label: l10n.alreadyPaid,
              selected: draft.alreadyPaid,
              onTap: () => notifier.update((d) => d.copyWith(alreadyPaid: true)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _PaidChoiceChip(
              label: l10n.notPaid,
              selected: !draft.alreadyPaid,
              onTap: () => notifier.update((d) => d.copyWith(alreadyPaid: false)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: l10n.expectedValue, style: labelStyle),
            TextSpan(text: '*', style: starStyle),
          ],
        ),
      ),
      const SizedBox(height: 8),
      AppTextField(
        required: !draft.alreadyPaid,
        hint: l10n.expectedValueHint,
        initialValue: draft.expectedValue?.toStringAsFixed(0),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
        onChanged: (v) => notifier.update(
          (d) => v.isEmpty
              ? d.copyWith(clearExpectedValue: true)
              : d.copyWith(expectedValue: double.tryParse(v)),
        ),
      ),
      const SizedBox(height: 18),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: l10n.invoicePhoto, style: labelStyle),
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
      Material(
        color: AppColors.primarySoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () =>
              notifier.update((d) => d.copyWith(invoiceAttached: true)),
          child: CustomPaint(
            painter: _DashedRRectPainter(
              color: AppColors.primary.withValues(alpha: 0.55),
              radius: 16,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 120,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    draft.invoiceAttached
                        ? Icons.check_circle_rounded
                        : Icons.file_upload_outlined,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    draft.invoiceAttached
                        ? l10n.invoiceAttached
                        : l10n.uploadFile,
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
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
    ];
  }

  List<Widget> _multiSection(
    BuildContext context,
    OrderDraft draft,
    OrderDraftNotifier notifier,
    AppLocalizations l10n,
  ) {
    return [
      for (var i = 0; i < draft.stops.length; i++) ...[
        RushCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppAssetIcon(
                    AssetPaths.iconRequestDelivery,
                    size: 28,
                    fallbackIcon: Icons.alt_route_rounded,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.stopN('${i + 1}'),
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                  if (draft.stops.length > 1)
                    IconButton(
                      onPressed: () => notifier.removeStop(i),
                      tooltip: l10n.removeStop,
                      icon: const Icon(Icons.close_rounded),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: l10n.storeName,
                required: true,
                initialValue: draft.stops[i].storeName,
                onChanged: (v) =>
                    notifier.setStop(i, draft.stops[i].copyWith(storeName: v)),
              ),
              const SizedBox(height: 12),
              AppTextField(
                label: l10n.shoppingRequest,
                hint: l10n.shoppingHint,
                required: true,
                maxLines: 2,
                initialValue: draft.stops[i].details,
                onChanged: (v) =>
                    notifier.setStop(i, draft.stops[i].copyWith(details: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (draft.stops.length < 3)
        OutlinedButton.icon(
          onPressed: notifier.addStop,
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.addStop),
        ),
    ];
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.title,
    required this.icon,
    required this.name,
    required this.phone,
    required this.onName,
    required this.onPhone,
  });

  final String title;
  final IconData icon;
  final String name;
  final String phone;
  final ValueChanged<String> onName;
  final ValueChanged<String> onPhone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Text(title, style: context.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: l10n.nameLabel,
            required: true,
            initialValue: name,
            textInputAction: TextInputAction.next,
            onChanged: onName,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: l10n.phoneLabel,
            required: true,
            hint: '+971 5X XXX XXXX',
            initialValue: phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            validator: (v) => _phoneValidator(context, v),
            onChanged: onPhone,
          ),
        ],
      ),
    );
  }
}

/// Green service banner for Personal Shopping details (Figma Frame 52-3).
class _ShoppingHero extends StatelessWidget {
  const _ShoppingHero({
    required this.title,
    required this.subtitle,
    this.onBack,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      color: AppColors.primarySoft,
      padding: EdgeInsets.fromLTRB(16, top + 8, 16, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Material(
            color: AppColors.white,
            shape: const CircleBorder(),
            elevation: 1,
            shadowColor: AppColors.black.withValues(alpha: 0.08),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onBack,
              child: const SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 18,
                  color: AppColors.grey800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: AppColors.grey900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.grey600,
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            AssetPaths.homeShoppingBag,
            width: 88,
            height: 88,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.shopping_bag_rounded,
              size: 64,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaidChoiceChip extends StatelessWidget {
  const _PaidChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.grey300,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? AppColors.primary : AppColors.grey400,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: context.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? AppColors.primaryDeep : AppColors.grey700,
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

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color, required this.radius});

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
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0;
      const gap = 4.0;
      while (distance < metric.length) {
        final next = (distance + dash).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Step 4 — promo, tip, payment and the full cost summary.
class ReviewStep extends ConsumerStatefulWidget {
  const ReviewStep({super.key, required this.serviceId});

  final int serviceId;

  @override
  ConsumerState<ReviewStep> createState() => _ReviewStepState();
}

class _ReviewStepState extends ConsumerState<ReviewStep> {
  final _promo = TextEditingController();
  String? _promoError;

  @override
  void initState() {
    super.initState();
    _promo.text = ref.read(orderDraftProvider(widget.serviceId)).promoCode ?? '';
  }

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final code = _promo.text.trim();
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (code.isEmpty) {
      notifier.update((d) => d.copyWith(clearPromo: true));
      setState(() => _promoError = null);
      return;
    }
    if (PricingRules.isValidPromo(code)) {
      notifier.update((d) => d.copyWith(promoCode: code.toUpperCase()));
      setState(() => _promoError = null);
    } else {
      notifier.update((d) => d.copyWith(clearPromo: true));
      setState(() => _promoError = context.l10n.promoInvalid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.serviceId;
    final draft = ref.watch(orderDraftProvider(id));
    final price = ref.watch(draftPriceProvider(id));
    final user = ref.watch(currentUserProvider);
    final notifier = ref.read(orderDraftProvider(id).notifier);

    final stop = draft.stops.first;
    final shoppingContact = [
      if (draft.receiverName.trim().isNotEmpty) draft.receiverName.trim(),
      if (draft.receiverPhone.trim().isNotEmpty) draft.receiverPhone.trim(),
    ].join(' · ');

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        if (draft.isShopping) ...[
          // Figma Content sheet: Locations & contacts (not package copy).
          _ReviewSectionHeader(title: l10n.locationsAndContacts),
          const SizedBox(height: 10),
          RushCard(
            child: Column(
              children: [
                _LocContactRow(
                  label: l10n.pickupLocation.toUpperCase(),
                  address: draft.firstPickup?.fullAddress ?? '—',
                  contact: stop.storeName.trim().isEmpty
                      ? null
                      : stop.storeName.trim(),
                ),
                const Divider(height: 22),
                _LocContactRow(
                  label: l10n.dropoffLocation.toUpperCase(),
                  address: draft.lastDropoff?.fullAddress ?? '—',
                  contact: shoppingContact.isEmpty ? null : shoppingContact,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ReviewSectionHeader(title: l10n.shoppingRequest),
          const SizedBox(height: 10),
          RushCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    if (stop.storeName.trim().isNotEmpty) stop.storeName.trim(),
                    if (stop.details.trim().isNotEmpty) stop.details.trim(),
                  ].join(' · '),
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (draft.notes.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    draft.notes.trim(),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  draft.alreadyPaid ? l10n.alreadyPaid : l10n.notPaid,
                  style: context.textTheme.labelLarge?.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ReviewSectionHeader(title: l10n.timeAndPayment),
          const SizedBox(height: 10),
          RushCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.speed == DeliverySpeed.rush
                      ? l10n.rushInMinutes
                      : l10n.standard,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.minutesShort('${price.estimatedDeliveryMinutes}')}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  draft.paymentMethod == PaymentMethod.cash
                      ? l10n.payWithCash
                      : l10n.payWithCard,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CostSummaryCard(price: price, shoppingMode: true),
          const SizedBox(height: 18),
        ] else ...[
          RushCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(draft.kind.icon, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        draft.kind.title(l10n),
                        style: context.textTheme.titleSmall,
                      ),
                    ),
                    StatusChip(
                      label: draft.speed == DeliverySpeed.rush
                          ? l10n.rushInMinutes
                          : l10n.standard,
                      color: draft.speed == DeliverySpeed.rush
                          ? AppColors.secondaryDark
                          : AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                RouteSummary(
                  from: draft.firstPickup?.address ?? '—',
                  to: draft.lastDropoff?.address ?? '—',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        Text(l10n.promoCode, style: context.textTheme.titleMedium),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _promo,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: l10n.enterPromo,
                  prefixIcon: const Icon(Icons.confirmation_number_outlined),
                  errorText: _promoError,
                  suffixIcon: draft.promoCode == null
                      ? null
                      : const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.success,
                        ),
                ),
                onSubmitted: (_) => _applyPromo(),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _applyPromo,
                style: FilledButton.styleFrom(minimumSize: const Size(84, 54)),
                child: Text(l10n.apply),
              ),
            ),
          ],
        ),
        if (user != null && user.loyaltyPoints > 0) ...[
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: draft.useLoyalty,
            onChanged: (v) => notifier.update((d) => d.copyWith(useLoyalty: v)),
            title: Text(
              l10n.useLoyalty(
                '${user.loyaltyPoints}',
                context.money(user.loyaltyValue),
              ),
              style: context.textTheme.bodyMedium,
            ),
            secondary: const Icon(Icons.redeem_rounded, color: AppColors.secondary),
          ),
        ],
        const SizedBox(height: 24),
        Text(l10n.tipRider, style: context.textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: [
            for (final amount in const [5.0, 10.0, 15.0])
              ChoiceChip(
                label: Text(amount.toStringAsFixed(0)),
                selected: draft.tip == amount,
                onSelected: (_) =>
                    notifier.update((d) => d.copyWith(tip: amount)),
              ),
            ChoiceChip(
              label: Text(l10n.tipCustom),
              selected: draft.tip > 0 &&
                  draft.tip != 5 &&
                  draft.tip != 10 &&
                  draft.tip != 15,
              onSelected: (_) async {
                final controller = TextEditingController(
                  text: draft.tip > 0 ? draft.tip.toStringAsFixed(0) : '',
                );
                final value = await showDialog<double>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.tipCustom),
                    content: TextField(
                      controller: controller,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(hintText: l10n.tipLabel),
                      autofocus: true,
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(
                          ctx,
                          double.tryParse(controller.text.trim()) ?? 0,
                        ),
                        child: Text(l10n.apply),
                      ),
                    ],
                  ),
                );
                if (value != null) {
                  notifier.update((d) => d.copyWith(tip: value));
                }
              },
            ),
          ],
        ),
        if (!draft.isShopping) ...[
          const SizedBox(height: 24),
          Text(l10n.paymentLabel, style: context.textTheme.titleMedium),
          const SizedBox(height: 10),
          SelectableCard(
            compact: true,
            selected: draft.paymentMethod == PaymentMethod.card,
            onTap: () => notifier
                .update((d) => d.copyWith(paymentMethod: PaymentMethod.card)),
            icon: Icons.credit_card_rounded,
            title: l10n.payWithCard,
            subtitle: '•••• 4242',
          ),
          const SizedBox(height: 10),
          SelectableCard(
            compact: true,
            selected: draft.paymentMethod == PaymentMethod.cash,
            onTap: () => notifier
                .update((d) => d.copyWith(paymentMethod: PaymentMethod.cash)),
            icon: Icons.payments_rounded,
            title: l10n.payWithCash,
          ),
          const SizedBox(height: 24),
          CostSummaryCard(price: price),
        ] else ...[
          const SizedBox(height: 24),
          Text(l10n.paymentLabel, style: context.textTheme.titleMedium),
          const SizedBox(height: 10),
          SelectableCard(
            compact: true,
            selected: draft.paymentMethod == PaymentMethod.card,
            onTap: () => notifier
                .update((d) => d.copyWith(paymentMethod: PaymentMethod.card)),
            icon: Icons.credit_card_rounded,
            title: l10n.payWithCard,
            subtitle: '•••• 4242',
          ),
          const SizedBox(height: 10),
          SelectableCard(
            compact: true,
            selected: draft.paymentMethod == PaymentMethod.cash,
            onTap: () => notifier
                .update((d) => d.copyWith(paymentMethod: PaymentMethod.cash)),
            icon: Icons.payments_rounded,
            title: l10n.payWithCash,
          ),
        ],
      ],
    );
  }
}

class _ReviewSectionHeader extends StatelessWidget {
  const _ReviewSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

class _LocContactRow extends StatelessWidget {
  const _LocContactRow({
    required this.label,
    required this.address,
    this.contact,
  });

  final String label;
  final String address;
  final String? contact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Icon(Icons.circle, size: 10, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.textTheme.labelSmall?.copyWith(
                  color: AppColors.grey500,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (contact != null && contact!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  contact!,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// "Order Cost Summary" card (matches the Figma summary rows).
class CostSummaryCard extends StatelessWidget {
  const CostSummaryCard({
    super.key,
    required this.price,
    this.shoppingMode = false,
  });

  final PriceBreakdown price;
  final bool shoppingMode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RushCard(
      color: AppColors.white,
      borderColor: AppColors.grey200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.costSummary, style: context.textTheme.titleMedium),
          const SizedBox(height: 10),
          if (shoppingMode) ...[
            if (price.orderValue > 0)
              SummaryRow(
                label: l10n.orderValueEstimated,
                value: context.money(price.orderValue),
              ),
            SummaryRow(
              label: l10n.personalShoppingServices,
              value: context.money(price.deliveryFee),
            ),
          ] else ...[
            if (price.distanceKm > 0)
              SummaryRow(
                label: l10n.distanceLabel,
                value: l10n.distanceKm(Formatters.km(price.distanceKm)),
              ),
            SummaryRow(
              label: l10n.serviceFee,
              value: l10n.pricePerKmRate(context.money(price.perKmRate)),
            ),
            SummaryRow(
              label: l10n.distanceCharge(
                context.money(price.perKmRate),
                Formatters.km(price.distanceKm),
              ),
              value: context.money(price.distanceFee),
            ),
            if (price.vehicleFee > 0)
              SummaryRow(
                label: l10n.vehicleSurcharge,
                value: context.money(price.vehicleFee),
              ),
            SummaryRow(
              label: l10n.appCommissionFixed(
                context.money(price.appCommission),
              ),
              value: context.money(price.appCommission),
            ),
            if (price.orderValue > 0)
              SummaryRow(
                label: l10n.orderValue,
                value: context.money(price.orderValue),
              ),
          ],
          if (price.discount > 0)
            SummaryRow(
              label: l10n.discountLabel,
              value: '- ${context.money(price.discount)}',
              valueColor: AppColors.success,
            ),
          if (price.tip > 0)
            SummaryRow(label: l10n.tipLabel, value: context.money(price.tip)),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: SummaryRow(
              label: l10n.totalToPay,
              value: context.money(price.total),
              bold: true,
            ),
          ),
        ],
      ),
    );
  }
}
