import 'package:flutter/material.dart';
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
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/entities/order_draft.dart';
import '../providers/checkout_providers.dart';
import 'checkout_shared_widgets.dart';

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

class _StoreMultiOrderLegStepState
    extends ConsumerState<StoreMultiOrderLegStep> {
  late final TextEditingController _details;
  late final TextEditingController _name;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final stop =
        ref.read(orderDraftProvider(widget.serviceId)).stops[widget.orderIndex];
    _details = TextEditingController(text: stop.details);
    _name = TextEditingController(text: stop.legReceiverName);
    _phone = TextEditingController(text: stop.legReceiverPhone);
  }

  @override
  void dispose() {
    _details.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  StopDraft get _stop =>
      ref.read(orderDraftProvider(widget.serviceId)).stops[widget.orderIndex];

  Future<void> _pickCustomerLocation() async {
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final stop = draft.stops[widget.orderIndex];
    final isSend = draft.kind == ServiceKind.sendPackage;
    final place = await context.push<Place>(
      RoutePaths.locationPicker,
      extra: LocationPickerArgs(
        title: context.l10n.dropoffLocation,
        initial: isSend ? stop.dropoff : stop.pickup,
      ),
    );
    if (place == null || !mounted) return;
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    if (isSend) {
      notifier.setDropoff(widget.orderIndex, place);
    } else {
      notifier.setPickup(widget.orderIndex, place);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final stop = draft.stops[widget.orderIndex];
    final totalSteps = draft.stops.length + 2;
    final stepNo = widget.orderIndex + 1;
    final isSend = draft.kind == ServiceKind.sendPackage;
    final customerPlace = isSend ? stop.dropoff : stop.pickup;

    return Column(
      children: [
        Expanded(
          flex: 4,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _pickCustomerLocation,
                  child: MapCanvas(
                    pickup: _point(stop.pickup),
                    dropoff: _point(stop.dropoff),
                    height: double.infinity,
                    radius: 0,
                    simplified: true,
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      CheckoutRoundIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: widget.onBack,
                      ),
                      const SizedBox(width: 10),
                      _StepChip(text: l10n.routeStepOf(stepNo, totalSteps)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 6,
          child: Material(
            color: AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Form(
              key: widget.formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.grey200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.orderNumber(widget.orderIndex + 1),
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.dropoffLocation,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickCustomerLocation,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        hintText: l10n.enterDropoffLocation,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        customerPlace?.fullAddress ?? l10n.enterDropoffLocation,
                        style: TextStyle(
                          color: customerPlace == null
                              ? AppColors.grey400
                              : AppColors.grey900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.whatsInsideRequired,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  AppTextField(
                    controller: _details,
                    maxLines: 3,
                    hint: 'Type...',
                    onChanged: (v) => notifier.setStop(
                      widget.orderIndex,
                      _stop.copyWith(details: v),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.fieldRequired
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.handshake_outlined,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        l10n.receiverDetails,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.fullNameRequired,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _name,
                    onChanged: (v) => notifier.setStop(
                      widget.orderIndex,
                      _stop.copyWith(legReceiverName: v),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? l10n.fieldRequired
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.mobileNumberRequired,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  AppTextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    hint: l10n.phoneHint,
                    onChanged: (v) => notifier.setStop(
                      widget.orderIndex,
                      _stop.copyWith(legReceiverPhone: v),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return l10n.fieldRequired;
                      }
                      if (!Formatters.isValidUaeMobile(v)) {
                        return l10n.invalidPhone;
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.08),
            blurRadius: 8,
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );
  }
}

/// Figma screen 6 — confirm all multi-order routes + tip.
class StoreMultiConfirmRouteStep extends ConsumerWidget {
  const StoreMultiConfirmRouteStep({
    super.key,
    required this.serviceId,
    required this.onBack,
    required this.onEditOrder,
  });

  final int serviceId;
  final VoidCallback onBack;
  final ValueChanged<int> onEditOrder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(serviceId));
    final price = ref.watch(draftPriceProvider(serviceId));
    final notifier = ref.read(orderDraftProvider(serviceId).notifier);
    final kind = ServiceKind.fromId(serviceId);
    final totalSteps = draft.stops.length + 2;
    final legKm = price.distanceKm / draft.stops.length;
    final legFee = price.deliveryFee / draft.stops.length;

    return Column(
      children: [
        Expanded(
          flex: 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              MapCanvas(
                pickup: _point(draft.firstPickup),
                dropoff: _point(draft.lastDropoff),
                height: double.infinity,
                radius: 0,
                simplified: true,
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Row(
                    children: [
                      CheckoutRoundIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        onTap: onBack,
                      ),
                      const SizedBox(width: 10),
                      _StepChip(
                        text: l10n.routeStepOf(draft.stops.length, totalSteps),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 7,
          child: Material(
            color: const Color(0xFFF7F7F5),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Text(
                  l10n.confirmYourRoute,
                  style: context.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${kind.title(l10n)} · ${l10n.checkBothLocations}',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                  ),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < draft.stops.length; i++) ...[
                  _OrderRouteCard(
                    index: i,
                    stop: draft.stops[i],
                    distanceLabel: l10n.distanceKm(Formatters.km(legKm)),
                    feeLabel: context.money(legFee),
                    eta: l10n.estimatedDeliveryWindow(
                      '${price.estimatedDeliveryMinutes}',
                    ),
                    onEdit: () => onEditOrder(i),
                  ),
                  const SizedBox(height: 12),
                ],
                CheckoutTipCard(
                  selectedTip: draft.tip,
                  onSelect: (tip) =>
                      notifier.update((d) => d.copyWith(tip: tip)),
                  onCustom: () async {
                    final controller = TextEditingController(
                      text: draft.tip > 0 ? draft.tip.toStringAsFixed(0) : '',
                    );
                    final value = await showDialog<double>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text(l10n.tipCustom),
                        content: TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(prefixText: 'AED '),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(l10n.cancel),
                          ),
                          TextButton(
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
          ),
        ),
      ],
    );
  }
}

class _OrderRouteCard extends StatelessWidget {
  const _OrderRouteCard({
    required this.index,
    required this.stop,
    required this.distanceLabel,
    required this.feeLabel,
    required this.eta,
    required this.onEdit,
  });

  final int index;
  final StopDraft stop;
  final String distanceLabel;
  final String feeLabel;
  final String eta;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
              const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                l10n.orderNumber(index + 1),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _AddrRow(
            label: l10n.pickupLocation,
            value: stop.pickup?.fullAddress ?? '—',
            onEdit: onEdit,
          ),
          const SizedBox(height: 8),
          _AddrRow(
            label: l10n.dropoffLocation,
            value: stop.dropoff?.fullAddress ?? '—',
            onEdit: onEdit,
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      distanceLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      feeLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  eta,
                  style: const TextStyle(fontSize: 12, color: AppColors.grey600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddrRow extends StatelessWidget {
  const _AddrRow({
    required this.label,
    required this.value,
    required this.onEdit,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 4),
          child: Icon(Icons.circle, size: 10, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.grey500,
                ),
              ),
              Text(value),
            ],
          ),
        ),
        TextButton(
          onPressed: onEdit,
          child: Text(context.l10n.edit),
        ),
      ],
    );
  }
}

/// Figma screen 7 — order confirmed review + offers + terms.
class StoreMultiReviewStep extends ConsumerStatefulWidget {
  const StoreMultiReviewStep({
    super.key,
    required this.serviceId,
    required this.onBack,
  });

  final int serviceId;
  final VoidCallback onBack;

  @override
  ConsumerState<StoreMultiReviewStep> createState() =>
      _StoreMultiReviewStepState();
}

class _StoreMultiReviewStepState extends ConsumerState<StoreMultiReviewStep> {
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
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: controller,
                hint: context.l10n.promoCode,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, controller.text.trim()),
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
    notifier.update((d) => d.copyWith(promoCode: code.toUpperCase()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final price = ref.watch(draftPriceProvider(widget.serviceId));
    final notifier = ref.read(orderDraftProvider(widget.serviceId).notifier);
    final totalSteps = draft.stops.length + 2;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Row(
          children: [
            CheckoutRoundIconButton(
              icon: Icons.arrow_back_ios_new_rounded,
              onTap: widget.onBack,
            ),
            const SizedBox(width: 10),
            _StepChip(text: l10n.routeStepOf(totalSteps - 1, totalSteps)),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: Image.asset(
            AssetPaths.storeMultiHero,
            height: 120,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.storefront_rounded,
              size: 96,
              color: AppColors.primary,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: 'Order ',
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: 'Confirmed',
                style: context.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.orderConfirmedBody,
          textAlign: TextAlign.center,
          style: context.textTheme.bodyMedium?.copyWith(
            color: AppColors.grey500,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.ordersPickedFromStore(draft.stops.length),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _AddrRow(
                label: l10n.pickupLocation,
                value: draft.firstPickup?.fullAddress ?? '—',
                onEdit: widget.onBack,
              ),
              const SizedBox(height: 8),
              _AddrRow(
                label: l10n.dropoffLocation,
                value: l10n.locationsCount(draft.stops.length),
                onEdit: widget.onBack,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        CheckoutOffersRewardsCard(
          discountLabel: l10n.totalDiscount,
          discountValue: context.money(price.discount),
          onPromoTap: _promoSheet,
          loyaltyActive: draft.useLoyalty,
          onLoyaltyTap: () => notifier.update(
            (d) => d.copyWith(useLoyalty: !d.useLoyalty),
          ),
        ),
        const SizedBox(height: 14),
        CheckboxListTile(
          value: draft.termsAccepted,
          onChanged: (v) =>
              notifier.update((d) => d.copyWith(termsAccepted: v ?? false)),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          activeColor: AppColors.primary,
          title: Text(
            l10n.agreePackageTerms,
            style: const TextStyle(fontSize: 13, height: 1.35),
          ),
        ),
      ],
    );
  }
}
