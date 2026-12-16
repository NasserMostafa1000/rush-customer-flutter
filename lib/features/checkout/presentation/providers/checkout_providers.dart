import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/place.dart';
import '../../../../shared/services/road_route.dart';
import '../../../addresses/data/datasources/google_places_service.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../orders/domain/entities/delivery_order.dart';
import '../../../orders/presentation/providers/orders_providers.dart';
import '../../../payments/presentation/providers/payments_providers.dart';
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
    final mode = OrderFlowPolicy.defaultMode(kind);

    return switch (kind) {
      ServiceKind.sendPackage => OrderDraft(
          serviceId: serviceId,
          fulfillmentMode: mode,
          senderName: me.name,
          senderPhone: me.phone,
          stops: const [StopDraft()],
        ),
      ServiceKind.receivePackage => OrderDraft(
          serviceId: serviceId,
          fulfillmentMode: mode,
          receiverName: me.name,
          receiverPhone: me.phone,
          payer: Payer.receiver,
          stops: const [StopDraft()],
        ),
      ServiceKind.personalShopping || ServiceKind.requestDelivery => OrderDraft(
          serviceId: serviceId,
          fulfillmentMode: mode,
          receiverName: me.name,
          receiverPhone: me.phone,
          stops: const [StopDraft()],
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
    // Multi orders: one shared pickup; only requestDelivery shares drop-off.
    final sharesPickup = state.kind != ServiceKind.requestDelivery;
    while (existing.length < count) {
      existing.add(
        StopDraft(
          pickup: sharesPickup ? sharedPickup : null,
          dropoff: sharesPickup ? null : sharedDropoff,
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

  /// Store multi orders (send / receive) → one shared pickup. Otherwise per-leg.
  void setPickup(int index, Place place) {
    if (state.isMultiStop && state.kind != ServiceKind.requestDelivery) {
      state = state.copyWith(
        stops: [for (final s in state.stops) s.copyWith(pickup: place)],
      );
    } else {
      setStop(index, state.stops[index].copyWith(pickup: place));
    }
  }

  /// Legacy requestDelivery → shared drop-off. Multi orders → one per customer.
  void setDropoff(int index, Place place) {
    if (state.isMultiStop && state.kind == ServiceKind.requestDelivery) {
      state = state.copyWith(
        stops: [for (final s in state.stops) s.copyWith(dropoff: place)],
      );
    } else {
      setStop(index, state.stops[index].copyWith(dropoff: place));
    }
  }

  void addStop() {
    if (state.stops.length >= OrderFlowPolicy.maxMultiOrders) return;
    // Only requestDelivery shares its drop-off; multi orders share the pickup.
    final dropoff = state.kind == ServiceKind.requestDelivery
        ? state.stops.first.dropoff
        : null;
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

/// Route legs of the draft as a stable key: "lat,lng>lat,lng|...#vehicle".
final _draftLegsKeyProvider =
    Provider.autoDispose.family<String, int>((ref, serviceId) {
  final draft = ref.watch(orderDraftProvider(serviceId));
  final legs = [
    for (final s in draft.stops)
      if (s.pickup != null && s.dropoff != null)
        '${s.pickup!.latitude},${s.pickup!.longitude}>'
            '${s.dropoff!.latitude},${s.dropoff!.longitude}',
  ];
  return '${legs.join('|')}#${draft.vehicle.code}';
});

/// Total street distance of the draft (Google Routes), null until known.
final draftRoadDistanceProvider =
    FutureProvider.autoDispose.family<double?, int>((ref, serviceId) async {
  final key = ref.watch(_draftLegsKeyProvider(serviceId));
  final parts = key.split('#');
  if (parts.first.isEmpty) return null;
  final twoWheeler = parts.last == VehicleType.motorcycle.code;
  var total = 0.0;
  for (final leg in parts.first.split('|')) {
    final ends = leg.split('>');
    final a = ends.first.split(',').map(double.parse).toList();
    final b = ends.last.split(',').map(double.parse).toList();
    // Backend (server key) first, same source the server prices with.
    final km = (await fetchRoadRoute(ref, [(a[0], a[1]), (b[0], b[1])]))?.km ??
        await GooglePlacesService.instance.drivingDistanceKm(
          a[0],
          a[1],
          b[0],
          b[1],
          twoWheeler: twoWheeler,
        );
    if (km == null) return null; // keep the estimate rather than a partial sum
    total += km;
  }
  return total;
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
    // Points are turned into balance from the Loyalty page, not at checkout.
    availablePoints: 0,
    aedPerPoint: aedPerPoint,
    vehicleSurcharges: surcharges,
    roadDistanceKm:
        ref.watch(draftRoadDistanceProvider(serviceId)).asData?.value,
  );
});

/// Submits the draft as a new order and returns it.
Future<DeliveryOrder> submitOrderDraft(WidgetRef ref, int serviceId) {
  final draft = ref.read(orderDraftProvider(serviceId));
  final service = ref.read(draftServiceProvider(serviceId));
  final price = ref.read(draftPriceProvider(serviceId));
  final request = _buildRequest(
    service: service,
    draft: draft,
    price: price,
    savedCardId: ref.read(selectedSavedCardProvider),
  );
  return ref.read(orderActionsProvider).create(request);
}
