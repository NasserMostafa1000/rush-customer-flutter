import '../../authentication/domain/entities/app_user.dart';
import '../../home/domain/entities/delivery_service.dart';
import 'entities/order_draft.dart';

/// Wizard shape used by [CreateOrderPage].
enum CheckoutFlowType {
  /// Personal shopping immersive wizard.
  shopping,

  /// Classic Send/Receive (personal user, or store who chose Single).
  packageSingle,

  /// Store Multiple Orders flow (Figma screens 3→8).
  packageMulti,
}

/// Authoritative branching for create-order.
///
/// ## Who sees which flow
///
/// | Account | Service | Mode | Flow |
/// |---------|---------|------|------|
/// | any | Personal shopping | — | [shopping] |
/// | personal | Send / Receive | — | [packageSingle] (no mode gate) |
/// | store | Send / Receive | Single | [packageSingle] (same as personal) |
/// | store | Send / Receive | Multiple | [packageMulti] |
///
/// Multiple is capped at [maxMultiOrders] and forces [VehicleType.car].
abstract final class OrderFlowPolicy {
  static const int minMultiOrders = 2;
  static const int maxMultiOrders = 4;

  static bool isStoreUser(AppUser? user) => user?.userType == UserType.store;

  static bool isPackageService(ServiceKind kind) =>
      kind == ServiceKind.sendPackage || kind == ServiceKind.receivePackage;

  /// Store + Send/Receive → show Create Delivery Request (Single/Multiple).
  static bool requiresStoreDeliveryGate({
    required AppUser? user,
    required ServiceKind kind,
  }) =>
      isStoreUser(user) && isPackageService(kind);

  static OrderFulfillmentMode defaultMode(ServiceKind kind) {
    if (kind == ServiceKind.requestDelivery) {
      return OrderFulfillmentMode.multiple;
    }
    return OrderFulfillmentMode.single;
  }

  static CheckoutFlowType resolve({
    required ServiceKind kind,
    required OrderFulfillmentMode mode,
  }) {
    if (kind == ServiceKind.personalShopping) {
      return CheckoutFlowType.shopping;
    }
    if (kind == ServiceKind.requestDelivery ||
        mode == OrderFulfillmentMode.multiple) {
      return CheckoutFlowType.packageMulti;
    }
    return CheckoutFlowType.packageSingle;
  }

  static CheckoutFlowType resolveDraft({
    required AppUser? user,
    required OrderDraft draft,
  }) {
    final mode = requiresStoreDeliveryGate(user: user, kind: draft.kind)
        ? draft.fulfillmentMode
        : defaultMode(draft.kind);
    return resolve(kind: draft.kind, mode: mode);
  }
}
