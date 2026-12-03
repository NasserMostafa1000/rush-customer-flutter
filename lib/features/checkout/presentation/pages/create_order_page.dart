import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/order_flow_policy.dart';
import '../providers/checkout_providers.dart';
import '../widgets/checkout_shared_widgets.dart';
import '../widgets/delivery_route_steps.dart';
import '../widgets/details_review_steps.dart';
import '../widgets/shopping_flow_steps.dart';
import '../widgets/store_delivery_request_step.dart';
import '../widgets/store_multi_order_steps.dart';

/// Create-order wizard — branching owned by [OrderFlowPolicy].
class CreateOrderPage extends ConsumerStatefulWidget {
  const CreateOrderPage({
    super.key,
    required this.serviceId,
    this.rush = false,
  });

  final int serviceId;
  final bool rush;

  @override
  ConsumerState<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends ConsumerState<CreateOrderPage> {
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
            onEditOrder: (i) => setState(() => _step = 1 + i),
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
    final legStep = _step - 1;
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
        DeliveryStep(serviceId: widget.serviceId),
        RouteStep(serviceId: widget.serviceId),
        DetailsStep(serviceId: widget.serviceId, formKey: _formKey),
        ReviewStep(serviceId: widget.serviceId),
      ];

  Future<void> _next() async {
    final l10n = context.l10n;
    final draft = ref.read(orderDraftProvider(widget.serviceId));

    if (_onGate) {
      setState(() => _step++);
      return;
    }

    if (_isMulti) {
      if (!_validateMultiStep(draft)) return;
    } else if (_isShopping) {
      if (!_validateShoppingStep(draft)) return;
    } else {
      final pkgIndex = _needsStoreGate ? _step - 1 : _step;
      if (pkgIndex == 1 && !draft.routeComplete) {
        context.showSnackBar(l10n.routeRequired, isError: true);
        return;
      }
      if (pkgIndex == 2) {
        if (!(_formKey.currentState?.validate() ?? false)) return;
        if (OrderFlowPolicy.isPackageService(draft.kind) &&
            !draft.termsAccepted) {
          context.showSnackBar(l10n.agreePackageTerms, isError: true);
          return;
        }
      }
    }

    if (_step < _lastStep) {
      setState(() => _step++);
      return;
    }
    await _placeOrder();
  }

  /// Whether the current step has every required field filled — drives the
  /// enabled (green) / disabled (grey) state of the bottom CTA. Mirrors the
  /// checks in [_next] without showing any error.
  bool _canContinue(OrderDraft draft) {
    if (_onGate) return true;
    bool phoneOk(String v) => Formatters.isValidUaeMobile(v);
    bool filled(String v) => v.trim().isNotEmpty;

    if (_isMulti) {
      final legIndex = _step - 1;
      if (legIndex >= 0 && legIndex < draft.stops.length) {
        final stop = draft.stops[legIndex];
        return stop.pickup != null &&
            stop.dropoff != null &&
            filled(stop.details) &&
            filled(stop.legReceiverName) &&
            phoneOk(stop.legReceiverPhone);
      }
      if (_step == _lastStep) return draft.termsAccepted;
      return true;
    }

    if (_isShopping) {
      final stop = draft.stops.first;
      return switch (_step) {
        1 => filled(stop.storeName) &&
            filled(stop.details) &&
            (draft.alreadyPaid ||
                (draft.expectedValue != null && draft.expectedValue! > 0)),
        2 => stop.pickup != null &&
            filled(draft.senderName) &&
            phoneOk(draft.senderPhone),
        3 => stop.dropoff != null &&
            filled(draft.receiverName) &&
            phoneOk(draft.receiverPhone),
        5 => draft.termsAccepted,
        _ => true,
      };
    }

    final pkgIndex = _needsStoreGate ? _step - 1 : _step;
    if (pkgIndex == 1) return draft.routeComplete;
    if (pkgIndex == 2) {
      final isPackage = OrderFlowPolicy.isPackageService(draft.kind);
      if (isPackage &&
          (!filled(draft.senderName) ||
              !phoneOk(draft.senderPhone) ||
              !filled(draft.stops.first.details) ||
              !draft.termsAccepted)) {
        return false;
      }
      if (!filled(draft.receiverName) || !phoneOk(draft.receiverPhone)) {
        return false;
      }
      if (draft.isMultiStop &&
          draft.stops.any((s) => !filled(s.storeName) || !filled(s.details))) {
        return false;
      }
    }
    return true;
  }

  bool _validateMultiStep(OrderDraft draft) {
    final l10n = context.l10n;
    final legIndex = _step - 1;
    if (legIndex >= 0 && legIndex < draft.stops.length) {
      if (!(_formKey.currentState?.validate() ?? false)) return false;
      final stop = draft.stops[legIndex];
      final isSend = draft.kind == ServiceKind.sendPackage;
      final place = isSend ? stop.dropoff : stop.pickup;
      if (place == null ||
          stop.details.trim().isEmpty ||
          stop.legReceiverName.trim().isEmpty ||
          !Formatters.isValidUaeMobile(stop.legReceiverPhone)) {
        context.showSnackBar(l10n.fieldRequired, isError: true);
        return false;
      }
      // Ensure shared store endpoint exists.
      if (isSend && stop.pickup == null) {
        context.showSnackBar(l10n.routeRequired, isError: true);
        return false;
      }
      if (!isSend && stop.dropoff == null) {
        context.showSnackBar(l10n.routeRequired, isError: true);
        return false;
      }
      return true;
    }
    // Review step
    if (_step == _lastStep && !draft.termsAccepted) {
      context.showSnackBar(l10n.agreePackageTerms, isError: true);
      return false;
    }
    return true;
  }

  bool _validateShoppingStep(OrderDraft draft) {
    final l10n = context.l10n;
    switch (_step) {
      case 1:
        if (!(_formKey.currentState?.validate() ?? false)) return false;
        final stop = draft.stops.first;
        if (stop.storeName.trim().isEmpty || stop.details.trim().isEmpty) {
          context.showSnackBar(l10n.fieldRequired, isError: true);
          return false;
        }
        if (!draft.alreadyPaid &&
            (draft.expectedValue == null || draft.expectedValue! <= 0)) {
          context.showSnackBar(l10n.expectedValueHint, isError: true);
          return false;
        }
        return true;
      case 2:
        if (!(_formKey.currentState?.validate() ?? false)) return false;
        if (draft.stops.first.pickup == null ||
            draft.senderName.trim().isEmpty ||
            !Formatters.isValidUaeMobile(draft.senderPhone)) {
          context.showSnackBar(l10n.fieldRequired, isError: true);
          return false;
        }
        return true;
      case 3:
        if (!(_formKey.currentState?.validate() ?? false)) return false;
        if (draft.stops.first.dropoff == null ||
            draft.receiverName.trim().isEmpty ||
            !Formatters.isValidUaeMobile(draft.receiverPhone)) {
          context.showSnackBar(l10n.fieldRequired, isError: true);
          return false;
        }
        return true;
      case 5:
        if (!draft.termsAccepted) {
          context.showSnackBar(l10n.agreePackageTerms, isError: true);
          return false;
        }
        return true;
      default:
        return true;
    }
  }

  Future<void> _placeOrder() async {
    final l10n = context.l10n;
    if (!ref.read(authControllerProvider).isAuthenticated) {
      context.showSnackBar(l10n.signInRequired, isError: true);
      context.push(RoutePaths.login);
      return;
    }
    setState(() => _submitting = true);
    try {
      if (_isShopping || _isMulti) {
        ref.read(orderDraftProvider(widget.serviceId).notifier).update(
              (d) => d.copyWith(paymentMethod: PaymentMethod.card),
            );
      }
      final order = await submitOrderDraft(ref, widget.serviceId);
      if (!mounted) return;
      context.go(RoutePaths.orderConfirmedPath(order.id));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      context.showSnackBar(
        e.toString().replaceFirst('Exception: ', ''),
        isError: true,
      );
    }
  }

  void _back() {
    if (_step == 0) {
      context.pop();
    } else {
      setState(() => _step--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(orderDraftProvider(widget.serviceId));
    final user = ref.watch(currentUserProvider);
    final l10n = context.l10n;
    final steps = _buildSteps();
    final safeStep = _step.clamp(0, steps.length - 1);

    final immersiveShopping = _isShopping && _step >= 1;
    final immersiveMulti = _isMulti && !_onGate;
    final detailsLook = _isShopping && _step == 1;
    final confirmLook = _isShopping && _step == 4;
    final reviewLook = (_isShopping && _step == 6) ||
        (_isMulti && safeStep == steps.length - 1);
    final confirmMulti =
        _isMulti && safeStep == steps.length - 2; // confirm route
    final gateLook = _onGate;

    final showPackageProgress =
        !_isShopping && !_isMulti && !gateLook && !_needsStoreGate
            ? true
            : (!_isShopping && !_isMulti && !gateLook);

    String ctaLabel() {
      if (reviewLook) return l10n.goToPay;
      if (confirmLook || confirmMulti) return l10n.confirmRoute;
      if (safeStep == steps.length - 1) return l10n.placeOrder;
      return l10n.continueLabel;
    }

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: detailsLook || reviewLook || gateLook
            ? const Color(0xFFF7F7F5)
            : null,
        appBar: immersiveShopping || immersiveMulti || gateLook
            ? null
            : AppBar(
                leading: BackButton(onPressed: _back),
                title: Text(_kind.title(l10n)),
              ),
        body: Column(
          children: [
            if (showPackageProgress)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: StepProgress(
                  current: _needsStoreGate ? (_step - 1).clamp(0, 3) : _step,
                  labels: [
                    l10n.stepDelivery,
                    l10n.stepRoute,
                    l10n.stepDetails,
                    l10n.stepReview,
                  ],
                ),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: KeyedSubtree(
                  key: ValueKey(
                    '${_flowType.name}_${user?.userType.name}_${draftModeKey()}_$safeStep',
                  ),
                  child: steps[safeStep],
                ),
              ),
            ),
            CheckoutBottomBar(
              label: ctaLabel(),
              loading: _submitting,
              useFigmaStyle: detailsLook || gateLook || reviewLook,
              onNext: _canContinue(draft) ? _next : null,
            ),
          ],
        ),
      ),
    );
  }

  String draftModeKey() =>
      ref.read(orderDraftProvider(widget.serviceId)).fulfillmentMode.name;
}
