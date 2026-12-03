import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/place.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/map_canvas.dart';
import '../../../addresses/presentation/pages/location_picker_page.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../domain/usecases/calculate_price.dart';
import '../providers/checkout_providers.dart';
import 'checkout_shared_widgets.dart';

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
      color: AppColors.grey900,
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
                        initialValue:
                            draft.expectedValue?.toStringAsFixed(0),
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
                      _InvoiceUpload(
                        attached: draft.invoiceAttached,
                        onTap: () => notifier
                            .update((d) => d.copyWith(invoiceAttached: true)),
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
  final GlobalKey<FormState> formKey;
  final VoidCallback onBack;

  @override
  ConsumerState<ShoppingPickupStep> createState() => _ShoppingPickupStepState();
}

class _ShoppingPickupStepState extends ConsumerState<ShoppingPickupStep> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    _name = TextEditingController(text: draft.senderName);
    _phone = TextEditingController(text: draft.senderPhone);
    _notes = TextEditingController(text: draft.stops.first.pickupNotes);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title: context.l10n.pickupLocation,
        initial: draft.stops.first.pickup,
      ),
    );
    if (place != null) {
      ref.read(orderDraftProvider(widget.serviceId).notifier).setPickup(0, place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final pickup = draft.stops.first.pickup;
    final top = MediaQuery.paddingOf(context).top;

    return Form(
      key: widget.formKey,
      child: Column(
        children: [
          Expanded(
            flex: 38,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _pickLocation,
                        child: MapCanvas(
                          height: constraints.maxHeight,
                          radius: 0,
                          pickup: pickup == null
                              ? null
                              : MapPoint(pickup.latitude, pickup.longitude),
                          simplified: true,
                        ),
                      ),
                    ),
                    if (pickup != null)
                      const Align(
                        alignment: Alignment(0, -0.1),
                        child: _MapPinLabel(label: 'Pickup'),
                      ),
                    Positioned(
                      top: top + 8,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          _RoundBack(onTap: widget.onBack),
                          const Spacer(),
                          _StepPill(text: '1 of 7 · ${l10n.stepRoute}'),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Expanded(
            flex: 62,
            child: Material(
              color: AppColors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              clipBehavior: Clip.antiAlias,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.grey300,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.pickupLocation,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    key: ValueKey('pickup-${pickup?.fullAddress ?? 'empty'}'),
                    readOnly: true,
                    required: true,
                    hint: l10n.enterPickupLocation,
                    initialValue: pickup?.fullAddress,
                    onTap: _pickLocation,
                    suffix: const Icon(
                      Icons.map_outlined,
                      color: AppColors.primary,
                    ),
                    validator: (_) =>
                        pickup == null ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.pickupNotesOptional,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${_notes.text.characters.length} / 200',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _notes,
                    hint: l10n.notesHint,
                    maxLines: 3,
                    maxLength: 200,
                    counterText: '',
                    onChanged: (v) {
                      setState(() {});
                      notifier.setStop(
                        0,
                        draft.stops.first.copyWith(pickupNotes: v),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.senderDetails,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.fullNameRequired,
                    style: context.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _name,
                    required: true,
                    hint: l10n.fullName,
                    onChanged: (v) =>
                        notifier.update((d) => d.copyWith(senderName: v)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.mobileNumberRequired,
                    style: context.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  _UaePhoneRow(
                    controller: _phone,
                    onChanged: (v) =>
                        notifier.update((d) => d.copyWith(senderPhone: v)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma screen 5 — map + drop-off + notes + receiver.
class ShoppingDropoffStep extends ConsumerStatefulWidget {
  const ShoppingDropoffStep({
    super.key,
    required this.serviceId,
    required this.formKey,
    required this.onBack,
  });

  final int serviceId;
  final GlobalKey<FormState> formKey;
  final VoidCallback onBack;

  @override
  ConsumerState<ShoppingDropoffStep> createState() =>
      _ShoppingDropoffStepState();
}

class _ShoppingDropoffStepState extends ConsumerState<ShoppingDropoffStep> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    _name = TextEditingController(text: draft.receiverName);
    _phone = TextEditingController(text: draft.receiverPhone);
    _notes = TextEditingController(text: draft.stops.first.dropoffNotes);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title: context.l10n.dropoffLocation,
        initial: draft.stops.first.dropoff,
      ),
    );
    if (place != null) {
      ref
          .read(orderDraftProvider(widget.serviceId).notifier)
          .setDropoff(0, place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final pickup = draft.stops.first.pickup;
    final dropoff = draft.stops.first.dropoff;
    final top = MediaQuery.paddingOf(context).top;

    return Form(
      key: widget.formKey,
      child: Column(
        children: [
          Expanded(
            flex: 38,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: _pickLocation,
                        child: MapCanvas(
                          height: constraints.maxHeight,
                          radius: 0,
                          pickup: pickup == null
                              ? null
                              : MapPoint(pickup.latitude, pickup.longitude),
                          dropoff: dropoff == null
                              ? null
                              : MapPoint(dropoff.latitude, dropoff.longitude),
                          simplified: true,
                        ),
                      ),
                    ),
                    if (pickup != null)
                      const Align(
                        alignment: Alignment(-0.35, -0.15),
                        child: _MapPinLabel(label: 'Pickup'),
                      ),
                    if (dropoff != null)
                      const Align(
                        alignment: Alignment(0.35, 0.2),
                        child: _MapPinLabel(label: 'Dropoff'),
                      ),
                    Positioned(
                      top: top + 8,
                      left: 16,
                      right: 16,
                      child: Row(
                        children: [
                          _RoundBack(onTap: widget.onBack),
                          const Spacer(),
                          _StepPill(text: '2 of 7 · ${l10n.stepRoute}'),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Expanded(
            flex: 62,
            child: Material(
              color: AppColors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              clipBehavior: Clip.antiAlias,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.grey300,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.dropoffLocation,
                        style: context.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    key: ValueKey('dropoff-${dropoff?.fullAddress ?? 'empty'}'),
                    readOnly: true,
                    required: true,
                    hint: l10n.enterDropoffLocation,
                    initialValue: dropoff?.fullAddress,
                    onTap: _pickLocation,
                    suffix: const Icon(
                      Icons.map_outlined,
                      color: AppColors.primary,
                    ),
                    validator: (_) =>
                        dropoff == null ? l10n.fieldRequired : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.dropoffNotesOptional,
                          style: context.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${_notes.text.characters.length} / 200',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _notes,
                    hint: l10n.notesHint,
                    maxLines: 3,
                    maxLength: 200,
                    counterText: '',
                    onChanged: (v) {
                      setState(() {});
                      notifier.setStop(
                        0,
                        draft.stops.first.copyWith(dropoffNotes: v),
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.receiverDetails,
                    style: context.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.fullNameRequired,
                    style: context.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _name,
                    required: true,
                    hint: l10n.fullName,
                    onChanged: (v) =>
                        notifier.update((d) => d.copyWith(receiverName: v)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.mobileNumberRequired,
                    style: context.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  _UaePhoneRow(
                    controller: _phone,
                    onChanged: (v) =>
                        notifier.update((d) => d.copyWith(receiverPhone: v)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Figma screen 6 — confirm route + shopping cost breakdown.
class ShoppingConfirmRouteStep extends ConsumerWidget {
  const ShoppingConfirmRouteStep({
    super.key,
    required this.serviceId,
    required this.onBack,
    required this.onEditPickup,
    required this.onEditDropoff,
  });

  final int serviceId;
  final VoidCallback onBack;
  final VoidCallback onEditPickup;
  final VoidCallback onEditDropoff;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final price = ref.watch(draftPriceProvider(serviceId));
    final pickup = draft.stops.first.pickup;
    final dropoff = draft.stops.first.dropoff;
    final top = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Expanded(
          flex: 34,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  MapCanvas(
                    height: constraints.maxHeight,
                    radius: 0,
                    pickup: pickup == null
                        ? null
                        : MapPoint(pickup.latitude, pickup.longitude),
                    dropoff: dropoff == null
                        ? null
                        : MapPoint(dropoff.latitude, dropoff.longitude),
                    rider: pickup != null && dropoff != null
                        ? MapPoint(
                            (pickup.latitude + dropoff.latitude) / 2,
                            (pickup.longitude + dropoff.longitude) / 2,
                          )
                        : null,
                  ),
                  Positioned(
                    top: top + 8,
                    left: 16,
                    right: 16,
                    child: Row(
                      children: [
                        _RoundBack(onTap: onBack),
                        const Spacer(),
                        _StepPill(text: '3 of 7 · ${l10n.stepRoute}'),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Expanded(
          flex: 66,
          child: Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              children: [
                Text(
                  l10n.confirmYourRoute,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${l10n.personalShoppingTitle} · ${l10n.confirmRouteSubtitle}',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    children: [
                      _AddressEditRow(
                        label: l10n.pickupLocation.toUpperCase(),
                        value: pickup?.fullAddress ?? '—',
                        onEdit: onEditPickup,
                        dotAsset: AssetPaths.iconPickupDot,
                      ),
                      const Divider(height: 22),
                      _AddressEditRow(
                        label: l10n.dropoffLocation.toUpperCase(),
                        value: dropoff?.fullAddress ?? '—',
                        onEdit: onEditDropoff,
                        dotAsset: AssetPaths.iconDropoffDot,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              l10n.distanceKm(Formatters.km(price.distanceKm)),
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.routeDistance,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        color: AppColors.primaryTint,
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              l10n.minutesShort(
                                '${price.estimatedDeliveryMinutes}',
                              ),
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              l10n.estimatedTime,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: AppColors.grey600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.grey200),
                  ),
                  child: Column(
                    children: [
                      if (price.orderValue > 0)
                        _CostLine(
                          label: l10n.orderValueEstimated,
                          value: context.money(price.orderValue),
                        ),
                      _CostLine(
                        label: l10n.personalShoppingServices,
                        value: context.money(price.deliveryFee),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text(
                              l10n.totalToPay,
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              context.money(price.total),
                              style: context.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(
                        AssetPaths.iconInfoCircle,
                        width: 18,
                        height: 18,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.checkAddressesHint,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.grey700,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Shared chrome ───────────────────────────────────────────────────────────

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
          _RoundBack(onTap: onBack),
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

class _PaidChoice extends StatelessWidget {
  const _PaidChoice({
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
                      color:
                          selected ? AppColors.primaryDeep : AppColors.grey700,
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

class _InvoiceUpload extends StatelessWidget {
  const _InvoiceUpload({required this.attached, required this.onTap});

  final bool attached;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Material(
      color: AppColors.primarySoft.withValues(alpha: 0.55),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: CustomPaint(
          painter: _DashedBorderPainter(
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
                  attached
                      ? Icons.check_circle_rounded
                      : Icons.file_upload_outlined,
                  color: AppColors.primary,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  attached ? l10n.invoiceAttached : l10n.uploadFile,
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
    );
  }
}

class _UaePhoneRow extends StatelessWidget {
  const _UaePhoneRow({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final valid = Formatters.isValidUaeMobile(controller.text);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.grey200),
            ),
            child: const Text(
              '+971',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: AppTextField(
              controller: controller,
              required: true,
              hint: '5X XXX XXXX',
              keyboardType: TextInputType.phone,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
                LengthLimitingTextInputFormatter(12),
              ],
              onChanged: onChanged,
              validator: (v) => Formatters.isValidUaeMobile(v ?? '')
                  ? null
                  : context.l10n.invalidPhone,
              suffix: Icon(
                Icons.check_circle_rounded,
                color: valid ? AppColors.primary : AppColors.grey300,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundBack extends StatelessWidget {
  const _RoundBack({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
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
    );
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12,
          color: AppColors.grey800,
        ),
      ),
    );
  }
}

class _MapPinLabel extends StatelessWidget {
  const _MapPinLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
        const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 36),
      ],
    );
  }
}

class _AddressEditRow extends StatelessWidget {
  const _AddressEditRow({
    required this.label,
    required this.value,
    required this.onEdit,
    this.dotAsset,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;
  final String? dotAsset;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (dotAsset != null) ...[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Image.asset(
              dotAsset!,
              width: 22,
              height: 22,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.circle,
                size: 12,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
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
              const SizedBox(height: 4),
              Text(
                value,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onEdit,
          child: Text(
            context.l10n.edit,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}

class _CostLine extends StatelessWidget {
  const _CostLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: context.textTheme.bodyMedium)),
          Text(
            value,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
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
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// Figma page 1 after Confirm route — preferences + notes + terms.
class ShoppingPackageNotesStep extends ConsumerStatefulWidget {
  const ShoppingPackageNotesStep({
    super.key,
    required this.serviceId,
    required this.onBack,
  });

  final int serviceId;
  final VoidCallback onBack;

  @override
  ConsumerState<ShoppingPackageNotesStep> createState() =>
      _ShoppingPackageNotesStepState();
}

class _ShoppingPackageNotesStepState
    extends ConsumerState<ShoppingPackageNotesStep> {
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    _notes = TextEditingController(
      text: ref.read(orderDraftProvider(widget.serviceId)).notes,
    );
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  String _prefLabel(DeliveryPreference p) {
    final l10n = context.l10n;
    return switch (p) {
      DeliveryPreference.callOnArrival => l10n.prefCallArrival,
      DeliveryPreference.dontKnock => l10n.prefDontKnock,
      DeliveryPreference.leaveAtReception => l10n.prefReception,
      DeliveryPreference.ringBell => l10n.prefRingBell,
    };
  }

  String _prefAsset(DeliveryPreference p) => switch (p) {
        DeliveryPreference.callOnArrival => AssetPaths.iconPrefCallArrival,
        DeliveryPreference.dontKnock => AssetPaths.iconPrefDontKnock,
        DeliveryPreference.leaveAtReception => AssetPaths.iconPrefReception,
        DeliveryPreference.ringBell => AssetPaths.iconPrefRingBell,
      };

  IconData _prefIcon(DeliveryPreference p) => switch (p) {
        DeliveryPreference.callOnArrival => Icons.phone_in_talk_outlined,
        DeliveryPreference.dontKnock => Icons.notifications_off_outlined,
        DeliveryPreference.leaveAtReception => Icons.notifications_outlined,
        DeliveryPreference.ringBell => Icons.notifications_active_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final top = MediaQuery.paddingOf(context).top;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.primarySoft,
          padding: EdgeInsets.fromLTRB(16, top + 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RoundBack(onTap: widget.onBack),
                  const Spacer(),
                  _RoundIconBtn(
                    icon: Icons.headset_mic_outlined,
                    onTap: () => context.push(RoutePaths.support),
                  ),
                  const SizedBox(width: 8),
                  _RoundIconBtn(
                    icon: Icons.notifications_none_rounded,
                    badge: true,
                    onTap: () => context.push(RoutePaths.notifications),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '4 of 7 · ${l10n.stepDetails}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.packageStepTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  color: AppColors.grey900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.packageStepSubtitle,
                style: const TextStyle(
                  color: AppColors.grey600,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            children: [
              Text(
                l10n.deliveryPreferenceOptional,
                style: context.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: DeliveryPreference.values.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final p = DeliveryPreference.values[i];
                    final selected = draft.preference == p;
                    return SizedBox(
                      width: 100,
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
                                  ColorFiltered(
                                    colorFilter: ColorFilter.mode(
                                      selected
                                          ? AppColors.white
                                          : AppColors.primary,
                                      BlendMode.srcIn,
                                    ),
                                    child: Image.asset(
                                      _prefAsset(p),
                                      width: 28,
                                      height: 28,
                                      errorBuilder: (_, __, ___) => Icon(
                                        _prefIcon(p),
                                        size: 26,
                                        color: selected
                                            ? AppColors.white
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Expanded(
                                    child: Text(
                                      _prefLabel(p),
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.deliveryNotes,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${_notes.text.characters.length} / 200',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.grey500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AppTextField(
                controller: _notes,
                hint: l10n.notesHint,
                maxLines: 3,
                maxLength: 200,
                counterText: '',
                onChanged: (v) {
                  setState(() {});
                  notifier.update((d) => d.copyWith(notes: v));
                },
              ),
              const SizedBox(height: 8),
              Text(
                l10n.sealPackageHint,
                style: context.textTheme.bodySmall?.copyWith(
                  color: AppColors.grey500,
                ),
              ),
              const SizedBox(height: 16),
              Material(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
                child: CheckboxListTile(
                  value: draft.termsAccepted,
                  onChanged: (v) => notifier
                      .update((d) => d.copyWith(termsAccepted: v ?? false)),
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.primary,
                  contentPadding: const EdgeInsetsDirectional.only(end: 12),
                  title: Text(
                    l10n.agreePackageTerms,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.grey800,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Figma page 2 after Confirm route — Ready to send / Go to pay (card only).
class ShoppingReviewStep extends ConsumerStatefulWidget {
  const ShoppingReviewStep({
    super.key,
    required this.serviceId,
    required this.onBack,
    required this.onEditLocations,
    required this.onEditPackage,
    required this.onEditDelivery,
  });

  final int serviceId;
  final VoidCallback onBack;
  final VoidCallback onEditLocations;
  final VoidCallback onEditPackage;
  final VoidCallback onEditDelivery;

  @override
  ConsumerState<ShoppingReviewStep> createState() => _ShoppingReviewStepState();
}

class _ShoppingReviewStepState extends ConsumerState<ShoppingReviewStep> {
  @override
  void initState() {
    super.initState();
    // Personal shopping: card only — never cash.
    Future.microtask(() {
      ref.read(orderDraftProvider(widget.serviceId).notifier).update(
            (d) => d.copyWith(paymentMethod: PaymentMethod.card),
          );
    });
  }

  Future<void> _promoSheet() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final controller = TextEditingController(text: draft.promoCode ?? '');
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.viewInsetsOf(ctx).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.applyPromoCode,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: controller,
                hint: context.l10n.promoCode,
                autofocus: true,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      Navigator.pop(ctx, controller.text.trim()),
                  child: Text(context.l10n.apply),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (!mounted || code == null) return;
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (code.isEmpty) {
      notifier.update((d) => d.copyWith(clearPromo: true));
      return;
    }
    if (PricingRules.isValidPromo(code)) {
      notifier.update((d) => d.copyWith(promoCode: code.toUpperCase()));
      context.showSnackBar(context.l10n.promoApplied);
    } else {
      notifier.update((d) => d.copyWith(clearPromo: true));
      context.showSnackBar(context.l10n.promoInvalid, isError: true);
    }
  }

  Future<void> _customTip() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final controller = TextEditingController(
      text: draft.tip > 0 ? draft.tip.toStringAsFixed(0) : '',
    );
    final value = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.tipCustom),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(hintText: context.l10n.tipLabel),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              double.tryParse(controller.text.trim()) ?? 0,
            ),
            child: Text(context.l10n.apply),
          ),
        ],
      ),
    );
    if (value != null) {
      ref
          .read(orderDraftProvider(widget.serviceId).notifier)
          .update((d) => d.copyWith(tip: value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final price = ref.watch(draftPriceProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final stop = draft.stops.first;
    final top = MediaQuery.paddingOf(context).top;

    final senderContact = [
      if (draft.senderName.trim().isNotEmpty) draft.senderName.trim(),
      if (draft.senderPhone.trim().isNotEmpty)
        Formatters.uaePhone(draft.senderPhone),
    ].join(' · ');
    final receiverContact = [
      if (draft.receiverName.trim().isNotEmpty) draft.receiverName.trim(),
      if (draft.receiverPhone.trim().isNotEmpty)
        Formatters.uaePhone(draft.receiverPhone),
    ].join(' · ');

    final packageLine = [
      if (stop.storeName.trim().isNotEmpty) stop.storeName.trim(),
      if (stop.details.trim().isNotEmpty) stop.details.trim(),
    ].join(' · ');

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AppColors.primarySoft.withValues(alpha: 0.55),
          padding: EdgeInsets.fromLTRB(16, top + 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _RoundBack(onTap: widget.onBack),
                  const Spacer(),
                  _RoundIconBtn(
                    icon: Icons.headset_mic_outlined,
                    onTap: () => context.push(RoutePaths.support),
                  ),
                  const SizedBox(width: 8),
                  _RoundIconBtn(
                    icon: Icons.notifications_none_rounded,
                    badge: true,
                    onTap: () => context.push(RoutePaths.notifications),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '6 of 7 · ${l10n.stepReview}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.readyToSend,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  color: AppColors.grey900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.reviewDeliveryHint,
                style: const TextStyle(
                  color: AppColors.grey600,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              _ReviewCard(
                title: l10n.locationsAndContacts,
                onEdit: widget.onEditLocations,
                child: Column(
                  children: [
                    _LocRow(
                      label: l10n.pickupLocation.toUpperCase(),
                      address: draft.firstPickup?.fullAddress ?? '—',
                      contact: senderContact.isEmpty ? null : senderContact,
                      dotAsset: AssetPaths.iconPickupDot,
                    ),
                    const Divider(height: 22),
                    _LocRow(
                      label: l10n.dropoffLocation.toUpperCase(),
                      address: draft.lastDropoff?.fullAddress ?? '—',
                      contact:
                          receiverContact.isEmpty ? null : receiverContact,
                      dotAsset: AssetPaths.iconDropoffDot,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ReviewCard(
                title: l10n.stepDetails,
                onEdit: widget.onEditPackage,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      packageLine.isEmpty ? '—' : packageLine,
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
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _ReviewCard(
                title: l10n.timeAndPayment,
                onEdit: widget.onEditDelivery,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.asap} · ${l10n.pickupInMinutes}',
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${l10n.distanceKm(Formatters.km(price.distanceKm))} · ${l10n.deliveryAfterPickup('${price.estimatedDeliveryMinutes}')}',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.cardPaymentReview,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.grey200),
                ),
                child: Column(
                  children: [
                    if (price.orderValue > 0)
                      _CostLine(
                        label: l10n.orderValueEstimated,
                        value: context.money(price.orderValue),
                      ),
                    _CostLine(
                      label: l10n.personalShoppingServices,
                      value: context.money(price.deliveryFee),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Text(
                            l10n.totalToPay,
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            context.money(price.total),
                            style: context.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CheckoutOffersRewardsCard(
                discountLabel: l10n.totalDiscount,
                discountValue: context.money(price.discount),
                onPromoTap: _promoSheet,
                loyaltyActive: draft.useLoyalty,
                onLoyaltyTap: () => notifier.update(
                  (d) => d.copyWith(useLoyalty: !d.useLoyalty),
                ),
              ),
              const SizedBox(height: 12),
              CheckoutTipCard(
                selectedTip: draft.tip,
                onSelect: (tip) =>
                    notifier.update((d) => d.copyWith(tip: tip)),
                onCustom: _customTip,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundIconBtn extends StatelessWidget {
  const _RoundIconBtn({
    required this.icon,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 1,
      shadowColor: AppColors.black.withValues(alpha: 0.08),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.grey800),
              if (badge)
                const Positioned(
                  top: 10,
                  right: 10,
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({
    required this.title,
    required this.onEdit,
    required this.child,
  });

  final String title;
  final VoidCallback onEdit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: onEdit,
                child: Text(
                  context.l10n.edit,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _LocRow extends StatelessWidget {
  const _LocRow({
    required this.label,
    required this.address,
    this.contact,
    this.dotAsset,
  });

  final String label;
  final String address;
  final String? contact;
  final String? dotAsset;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Image.asset(
            dotAsset ?? AssetPaths.iconPickupDot,
            width: 20,
            height: 20,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.circle,
              size: 10,
              color: AppColors.primary,
            ),
          ),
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

