part of 'create_order_page.dart';

/// Per-step validation for the create-order wizard.
abstract class _CreateOrderValidation extends _CreateOrderFlowBase {
  /// Whether the current step has every required field filled — drives the
  /// enabled (green) / disabled (grey) state of the bottom CTA. Mirrors the
  /// checks in [_next] without showing any error.
  bool _canContinue(OrderDraft draft) {
    if (_onGate) return true;
    bool phoneOk(String v) => Formatters.isValidUaeMobile(v);
    bool filled(String v) => v.trim().isNotEmpty;

    if (_isMulti) {
      // Step 1: the one shared pickup (its own page).
      if (_step == 1) {
        return draft.stops.first.pickup != null &&
            filled(draft.senderName) &&
            phoneOk(draft.senderPhone);
      }
      final legIndex = _step - 2;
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
    if (pkgIndex == 1) {
      return draft.stops.first.pickup != null &&
          filled(draft.senderName) &&
          phoneOk(draft.senderPhone);
    }
    if (pkgIndex == 2) {
      return draft.stops.first.dropoff != null &&
          filled(draft.receiverName) &&
          phoneOk(draft.receiverPhone);
    }
    if (pkgIndex == 3) return draft.routeComplete;
    if (pkgIndex == 4) {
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
    if (_step == 1) {
      if (!(_formKey.currentState?.validate() ?? false)) return false;
      if (draft.stops.first.pickup == null ||
          draft.senderName.trim().isEmpty ||
          !Formatters.isValidUaeMobile(draft.senderPhone)) {
        context.showSnackBar(l10n.fieldRequired, isError: true);
        return false;
      }
      return true;
    }
    final legIndex = _step - 2;
    if (legIndex >= 0 && legIndex < draft.stops.length) {
      if (!(_formKey.currentState?.validate() ?? false)) return false;
      final stop = draft.stops[legIndex];
      if (stop.dropoff == null ||
          stop.details.trim().isEmpty ||
          stop.legReceiverName.trim().isEmpty ||
          !Formatters.isValidUaeMobile(stop.legReceiverPhone)) {
        context.showSnackBar(l10n.fieldRequired, isError: true);
        return false;
      }
      if (stop.pickup == null) {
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
}
