part of 'create_order_page.dart';

/// Step list and navigation state for the create-order wizard.
abstract class _CreateOrderFlowBase extends ConsumerState<CreateOrderPage> {
  final _formKey = GlobalKey<FormState>();
  int _step = 0;
  bool _submitting = false;
  ServiceKind get _kind => ServiceKind.fromId(widget.serviceId);

  bool get _needsStoreGate {
    final user = ref.read(currentUserProvider);
    return OrderFlowPolicy.requiresStoreDeliveryGate(user: user, kind: _kind);
  }

  CheckoutFlowType get _flowType {
    final user = ref.read(currentUserProvider);
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    return OrderFlowPolicy.resolveDraft(user: user, draft: draft);
  }

  bool get _isShopping => _flowType == CheckoutFlowType.shopping;
  bool get _isMulti => _flowType == CheckoutFlowType.packageMulti;
  bool get _onGate => _needsStoreGate && _step == 0;
  int get _lastStep => _buildSteps().length - 1;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      ref.read(servicesProvider);
      ref.read(transportationsProvider);
      if (widget.rush) {
        ref
            .read(orderDraftProvider(widget.serviceId).notifier)
            .update((d) => d.copyWith(speed: DeliverySpeed.rush));
      }
    });
  }

  List<Widget> _buildSteps() {
    switch (_flowType) {
      case CheckoutFlowType.shopping:
        return _shoppingSteps();
      case CheckoutFlowType.packageSingle:
        return [
          if (_needsStoreGate)
            StoreDeliveryRequestStep(
              serviceId: widget.serviceId,
              onBack: _back,
            ),
          ..._packageCoreSteps(deliveryStepOffset: _needsStoreGate ? 1 : 0),
        ];
      case CheckoutFlowType.packageMulti:
        final draft = ref.read(orderDraftProvider(widget.serviceId));
        final count = draft.stops.length;
        return [
          StoreDeliveryRequestStep(
            serviceId: widget.serviceId,
            onBack: _back,
          ),
          // One shared pickup where all the orders are collected.
          ShoppingPickupStep(
            serviceId: widget.serviceId,
            formKey: _step == 1 ? _formKey : null,
            onBack: _back,
          ),
          for (var i = 0; i < count; i++)
            StoreMultiOrderLegStep(
              serviceId: widget.serviceId,
              orderIndex: i,
              onBack: _back,
              formKey: i == _legFormIndex ? _formKey : null,
            ),
          StoreMultiConfirmRouteStep(
            serviceId: widget.serviceId,
            onBack: _back,
            onEditOrder: (i) => setState(() => _step = 2 + i),
          ),
          StoreMultiReviewStep(
            serviceId: widget.serviceId,
            onBack: _back,
          ),
        ];
    }
  }

  /// Which wizard index owns [_formKey] for the current multi leg.
  int get _legFormIndex {
    if (!_isMulti || _onGate) return -1;
    final draft = ref.read(orderDraftProvider(widget.serviceId));
    final legStep = _step - 2;
    if (legStep >= 0 && legStep < draft.stops.length) return legStep;
    return -1;
  }

  List<Widget> _shoppingSteps() => [
        DeliveryStep(serviceId: widget.serviceId),
        ShoppingDetailsStep(
          serviceId: widget.serviceId,
          formKey: _formKey,
          onBack: _back,
        ),
        ShoppingPickupStep(
          serviceId: widget.serviceId,
          formKey: _formKey,
          onBack: _back,
        ),
        ShoppingDropoffStep(
          serviceId: widget.serviceId,
          formKey: _formKey,
          onBack: _back,
        ),
        ShoppingConfirmRouteStep(
          serviceId: widget.serviceId,
          onBack: _back,
          onEditPickup: () => setState(() => _step = 2),
          onEditDropoff: () => setState(() => _step = 3),
        ),
        ShoppingPackageNotesStep(
          serviceId: widget.serviceId,
          onBack: _back,
        ),
        ShoppingReviewStep(
          serviceId: widget.serviceId,
          onBack: _back,
          onEditLocations: () => setState(() => _step = 2),
          onEditPackage: () => setState(() => _step = 5),
          onEditDelivery: () => setState(() => _step = 0),
        ),
      ];

  List<Widget> _packageCoreSteps({required int deliveryStepOffset}) => [
        DeliveryStep(
          serviceId: widget.serviceId,
          // The store request step already asked for the vehicle.
          showVehicle: deliveryStepOffset == 0,
        ),
        // Figma: pickup page (location, home/work, notes, sender).
        ShoppingPickupStep(
          serviceId: widget.serviceId,
          formKey: _formKey,
          onBack: _back,
        ),
        // Figma: drop-off page (location, home/work, notes, receiver).
        ShoppingDropoffStep(
          serviceId: widget.serviceId,
          formKey: _formKey,
          onBack: _back,
        ),
        PackageConfirmRouteStep(
          serviceId: widget.serviceId,
          onBack: _back,
          onEditPickup: () => setState(() => _step = (_needsStoreGate ? 2 : 1)),
          onEditDropoff: () =>
              setState(() => _step = (_needsStoreGate ? 3 : 2)),
        ),
        // Figma "What are you sending?" page.
        ShoppingPackageNotesStep(
          serviceId: widget.serviceId,
          formKey: _formKey,
          onBack: _back,
        ),
        PackageReviewStep(
          serviceId: widget.serviceId,
          onBack: _back,
          onEditLocations: () =>
              setState(() => _step = (_needsStoreGate ? 2 : 1)),
          onEditPackage: () =>
              setState(() => _step = (_needsStoreGate ? 5 : 4)),
          onEditDelivery: () =>
              setState(() => _step = (_needsStoreGate ? 1 : 0)),
        ),
      ];

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step--);
    }
  }
}
