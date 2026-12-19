import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../shared/widgets/figma_icons.dart';
import '../../../../shared/widgets/skyline_backdrop.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../notifications/presentation/providers/notifications_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/widgets/order_widgets.dart';
import '../../data/card_payment.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/order_flow_policy.dart';
import '../providers/checkout_providers.dart';
import '../widgets/bank_confirmation_dialog.dart';
import '../widgets/checkout_shared_widgets.dart';
import '../widgets/delivery_route_steps.dart';
import '../widgets/shopping_flow_steps.dart';
import '../widgets/store_delivery_request_step.dart';
import '../widgets/store_multi_order_steps.dart';

part 'create_order_flow_base.dart';
part 'create_order_validation.dart';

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

class _CreateOrderPageState extends _CreateOrderValidation {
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
      if (pkgIndex == 1) {
        if (!(_formKey.currentState?.validate() ?? false)) return;
        if (draft.stops.first.pickup == null ||
            draft.senderName.trim().isEmpty ||
            !Formatters.isValidUaeMobile(draft.senderPhone)) {
          context.showSnackBar(l10n.fieldRequired, isError: true);
          return;
        }
      }
      if (pkgIndex == 2) {
        if (!(_formKey.currentState?.validate() ?? false)) return;
        if (draft.stops.first.dropoff == null ||
            draft.receiverName.trim().isEmpty ||
            !Formatters.isValidUaeMobile(draft.receiverPhone)) {
          context.showSnackBar(l10n.fieldRequired, isError: true);
          return;
        }
      }
      if (pkgIndex == 3 && !draft.routeComplete) {
        context.showSnackBar(l10n.routeRequired, isError: true);
        return;
      }
      if (pkgIndex == 4) {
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
      // Card orders: pay now with Stripe; the webhook confirms the order.
      final paid = await CardPayment.payLastCreated();
      if (!mounted) return;
      if (paid == CardPaymentResult.cancelled ||
          paid == CardPaymentResult.failed) {
        final why =
            paid == CardPaymentResult.failed ? CardPayment.lastError : null;
        context.showSnackBar(
          why == null || why.trim().isEmpty
              ? l10n.paymentNotCompleted
              : '${l10n.paymentNotCompleted}\n$why',
          isError: true,
        );
        context.go(RoutePaths.orderDetailPath(order.id));
        return;
      }
      if (paid == CardPaymentResult.paid) {
        final confirmed = await showBankConfirmation(context, order.id);
        if (!mounted) return;
        if (!confirmed) {
          context.showSnackBar(l10n.bankStillConfirming);
          context.go(RoutePaths.orderDetailPath(order.id));
          return;
        }
      }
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
    final pkgStep = _needsStoreGate ? _step - 1 : _step;
    // Package pickup page is full-bleed (map header), like Figma.
    final pickupLook = !_isShopping &&
        !_isMulti &&
        !gateLook &&
        (pkgStep >= 1 && pkgStep <= 5);

    // Figma Frame 95: the first package step has only back / support / bell.
    final figmaFirstStep =
        !_isShopping && !_isMulti && !gateLook && pkgStep == 0;

    final showPackageProgress =
        !_isShopping && !_isMulti && !gateLook && !_needsStoreGate
            ? true
            : (!_isShopping && !_isMulti && !gateLook);

    String ctaLabel() {
      if (reviewLook) return l10n.goToPay;
      if (confirmLook || confirmMulti) return l10n.confirmRoute;
      if (pickupLook && pkgStep == 3) return l10n.confirmRoute;
      if (pickupLook && pkgStep == 5) {
        // Cash (sender or receiver) skips online payment.
        return draft.paymentMethod == PaymentMethod.cash
            ? l10n.placeOrder
            : l10n.goToPay;
      }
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
            ? (_isMulti ? Colors.white : const Color(0xFFF7F7F5))
            : null,
        appBar: immersiveShopping ||
                immersiveMulti ||
                gateLook ||
                pickupLook ||
                figmaFirstStep
            ? null
            : AppBar(
                leading: BackButton(onPressed: _back),
                title: Text(_kind.title(l10n)),
              ),
        // Figma: skyline only on the first step (Delivery Type).
        body: SkylineBackdrop(
          enabled: !_isShopping &&
              !_isMulti &&
              !_needsStoreGate &&
              !gateLook &&
              pkgStep == 0,
          child: Column(
            children: [
              if (figmaFirstStep)
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    child: Row(
                      children: [
                        FigmaRoundIcon(
                          asset: FigmaIcons.arrowLeft,
                          flipInRtl: true,
                          onTap: _back,
                        ),
                        const Spacer(),
                        FigmaHeaderActions(
                          unread: ref.watch(unreadNotificationsCountProvider),
                        ),
                      ],
                    ),
                  ),
                ),
              if (showPackageProgress && !pickupLook && !figmaFirstStep)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: StepProgress(
                    // Pickup and route share the Route label.
                    current: const [0, 1, 1, 1, 2, 3][pkgStep.clamp(0, 5)],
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
      ),
    );
  }

  String draftModeKey() =>
      ref.read(orderDraftProvider(widget.serviceId)).fulfillmentMode.name;
}
