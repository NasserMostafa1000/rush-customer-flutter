import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/place.dart';
import '../../../addresses/data/datasources/places_catalog.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../domain/entities/order_draft.dart';
import '../../domain/order_flow_policy.dart';
import '../../domain/usecases/build_order_request.dart';
import '../../domain/usecases/calculate_price.dart';

/// Wizard state for a single create-order session (auto-disposed on exit).
class OrderDraftNotifier extends AutoDisposeFamilyNotifier<OrderDraft, int> {
  @override
  OrderDraft build(int serviceId) {
    final user = ref.read(currentUserProvider);
    final kind = ServiceKind.fromId(serviceId);
    final me = (name: user?.name ?? '', phone: user?.phone ?? '');
    const here = PlacesCatalog.currentLocation;
    final mode = OrderFlowPolicy.defaultMode(kind);

    return switch (kind) {
      ServiceKind.sendPackage => OrderDraft(
          serviceId: serviceId,
          fulfillmentMode: mode,
          senderName: me.name,
          senderPhone: me.phone,
          stops: const [StopDraft(pickup: here)],
        ),
      ServiceKind.receivePackage => OrderDraft(
          serviceId: serviceId,
          fulfillmentMode: mode,
          receiverName: me.name,
          receiverPhone: me.phone,
          payer: Payer.receiver,
          stops: const [StopDraft(dropoff: here)],
        ),
      ServiceKind.personalShopping || ServiceKind.requestDelivery => OrderDraft(
          serviceId: serviceId,
          fulfillmentMode: mode,
          receiverName: me.name,
          receiverPhone: me.phone,
          stops: const [StopDraft(dropoff: here)],
        ),
    };
  }

  /// Store Single ↔ Multiple. Multiple forces car and resizes legs (2–4).
  void setFulfillmentMode(OrderFulfillmentMode mode, {int orderCount = 2}) {
    if (mode == OrderFulfillmentMode.single) {
      final first = state.stops.first;
      state = state.copyWith(
        fulfillmentMode: mode,
        stops: [first],
      );
      return;
    }
    final count = orderCount.clamp(
      OrderFlowPolicy.minMultiOrders,
      OrderFlowPolicy.maxMultiOrders,
    );
    _resizeStops(count);
    state = state.copyWith(
      fulfillmentMode: mode,
      vehicle: VehicleType.car,
    );
  }

  void setMultiOrderCount(int count) {
    final n = count.clamp(
      OrderFlowPolicy.minMultiOrders,
      OrderFlowPolicy.maxMultiOrders,
    );
    _resizeStops(n);
    state = state.copyWith(
      fulfillmentMode: OrderFulfillmentMode.multiple,
      vehicle: VehicleType.car,
    );
  }

  void _resizeStops(int count) {
    final existing = [...state.stops];
    final sharedPickup = existing.first.pickup;
    final sharedDropoff = existing.first.dropoff;
    final isSend = state.kind == ServiceKind.sendPackage;
    while (existing.length < count) {
      existing.add(
        StopDraft(
          pickup: isSend ? sharedPickup : null,
          dropoff: isSend ? null : sharedDropoff,
        ),
      );
    }
    if (existing.length > count) {
      existing.removeRange(count, existing.length);
    }
    state = state.copyWith(stops: existing);
  }

  void update(OrderDraft Function(OrderDraft draft) change) {
    state = change(state);
  }

  void setStop(int index, StopDraft stop) {
    final stops = [...state.stops];
    stops[index] = stop;
    state = state.copyWith(stops: stops);
  }

  /// Store Send Multiple → shared pickup (store). Otherwise per-leg.
  void setPickup(int index, Place place) {
    if (state.isMultiStop && state.kind == ServiceKind.sendPackage) {
      state = state.copyWith(
        stops: [for (final s in state.stops) s.copyWith(pickup: place)],
      );
    } else {
      setStop(index, state.stops[index].copyWith(pickup: place));
    }
  }

  /// Store Receive Multiple / legacy requestDelivery → shared drop-off.
  /// Store Send Multiple → per-order customer drop-off.
  void setDropoff(int index, Place place) {
    if (state.isMultiStop &&
        (state.kind == ServiceKind.receivePackage ||
            state.kind == ServiceKind.requestDelivery)) {
      state = state.copyWith(
        stops: [for (final s in state.stops) s.copyWith(dropoff: place)],
      );
    } else {
      setStop(index, state.stops[index].copyWith(dropoff: place));
    }
  }

  void addStop() {
    if (state.stops.length >= OrderFlowPolicy.maxMultiOrders) return;
    final dropoff = state.stops.first.dropoff;
    final pickup = state.stops.first.pickup;
    state = state.copyWith(
      stops: [
        ...state.stops,
        StopDraft(pickup: pickup, dropoff: dropoff),
      ],
    );
  }

  void removeStop(int index) {
    if (state.stops.length <= 1) return;
    final stops = [...state.stops]..removeAt(index);
    state = state.copyWith(stops: stops);
  }
}

final orderDraftProvider = NotifierProvider.autoDispose
    .family<OrderDraftNotifier, OrderDraft, int>(OrderDraftNotifier.new);

/// Catalog entry for the service being ordered.
///
/// Always returns immediately — uses [PricingDefaults] until the API responds.
final draftServiceProvider =
    Provider.autoDispose.family<DeliveryService, int>((ref, serviceId) {
  final services = ref.watch(servicesProvider).asData?.value;
  if (services != null) {
    for (final s in services) {
      if (s.id == serviceId) return s;
    }
  }
  return PricingDefaults.forKind(ServiceKind.fromId(serviceId));
});

const _calculatePrice = CalculatePrice();
const _buildRequest = BuildOrderRequest();

/// Live price for the current draft (always available via defaults).
final draftPriceProvider =
    Provider.autoDispose.family<PriceBreakdown, int>((ref, serviceId) {
  final draft = ref.watch(orderDraftProvider(serviceId));
  final service = ref.watch(draftServiceProvider(serviceId));
  final user = ref.watch(currentUserProvider);
  final surcharges = ref.watch(vehicleSurchargeMapProvider);
  final loyalty = ref.watch(loyaltySettingsProvider).asData?.value;
  final aedPerPoint = user?.aedPerPoint ??
      loyalty?.aedPerPoint ??
      LoyaltySettings.fallback.aedPerPoint;
  return _calculatePrice(
    service: service,
    draft: draft,
    availablePoints: user?.loyaltyPoints ?? 0,
    aedPerPoint: aedPerPoint,
    vehicleSurcharges: surcharges,
  );
});

/// Submits the draft as a new order and returns it.
Future<DeliveryOrder> submitOrderDraft(WidgetRef ref, int serviceId) {
  final draft = ref.read(orderDraftProvider(serviceId));
  final service = ref.read(draftServiceProvider(serviceId));
  final price = ref.read(draftPriceProvider(serviceId));
  final request = _buildRequest(service: service, draft: draft, price: price);
  return ref.read(orderActionsProvider).create(request);
}
