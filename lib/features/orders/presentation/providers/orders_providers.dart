import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/mock_orders_repository.dart';
import '../../data/repositories/orders_repository_impl.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/location_change.dart';
import '../../domain/repositories/orders_repository.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  if (EnvConfig.useMock) return MockOrdersRepository();
  return OrdersRepositoryImpl(ref.watch(dioProvider));
});

/// Query for the orders list: scope + free-text search.
typedef OrdersQuery = ({OrderScope scope, String search});

final ordersListProvider = FutureProvider.autoDispose
    .family<List<DeliveryOrder>, OrdersQuery>((ref, query) async {
  if (!ref.watch(authControllerProvider).isAuthenticated) return [];
  final result = await ref
      .watch(ordersRepositoryProvider)
      .list(scope: query.scope, search: query.search);
  return result.getOrThrow();
});

/// Active orders (home banner + badges).
final activeOrdersProvider = FutureProvider.autoDispose<List<DeliveryOrder>>(
  (ref) => ref.watch(
    ordersListProvider((scope: OrderScope.active, search: '')).future,
  ),
);

final orderProvider =
    FutureProvider.autoDispose.family<DeliveryOrder, String>((ref, id) async {
  final result = await ref.watch(ordersRepositoryProvider).get(id);
  return result.getOrThrow();
});

/// Reload one order everywhere it is shown.
void refreshOrder(Ref ref, String id) {
  ref
    ..invalidate(orderProvider(id))
    ..invalidate(ordersListProvider);
}

/// Adaptive tracking poll: faster while the rider is moving, slower when idle
/// or delivered — keeps thousands of concurrent customers from hammering API.
/// A dropped connection only delays the next try; the last position stays.
final trackingProvider =
    StreamProvider.autoDispose.family<TrackingInfo, String>((ref, id) async* {
  final repo = ref.watch(ordersRepositoryProvider);
  TrackingInfo? previous;
  var disposed = false;
  ref.onDispose(() => disposed = true);

  while (!disposed) {
    var delay = const Duration(seconds: 8);
    final result = await repo.tracking(id);
    if (disposed) return;
    final info = result.fold((_) => null, (i) => i);
    if (info != null) {
      yield info;
      final prev = previous;
      previous = info;
      if (prev != null &&
          (prev.status != info.status || prev.nextStop != info.nextStop)) {
        refreshOrder(ref, id);
      }
      if (!info.status.isActive) return;

      if (info.riderLat == null) {
        delay = const Duration(seconds: 5);
      } else if (prev?.riderLat == null) {
        delay = const Duration(seconds: 3);
      } else {
        final moved = (prev!.riderLat! - info.riderLat!).abs() > 0.00008 ||
            (prev.riderLng! - info.riderLng!).abs() > 0.00008;
        delay = Duration(seconds: moved ? 2 : 5);
      }
    }
    await Future<void>.delayed(delay);
  }
});

/// Actions that mutate orders with **smart** local updates (no full-list refetch
/// when we already have the new/updated order payload).
class OrderActions {
  const OrderActions(this._ref);

  final Ref _ref;

  OrdersRepository get _repo => _ref.read(ordersRepositoryProvider);

  void _patchOrderProviders(DeliveryOrder order) {
    // Update the single-order provider without touching unrelated queries.
    _ref.invalidate(orderProvider(order.id));

    // Soft-refresh list families: keep other scopes, but active/home must see it.
    _ref.invalidate(activeOrdersProvider);
    _ref.invalidate(ordersListProvider((scope: OrderScope.active, search: '')));
  }

  Future<DeliveryOrder> create(CreateOrderRequest request) async {
    final order = (await _repo.create(request)).getOrThrow();
    // Smart: only active list + detail — not every search/history query.
    _patchOrderProviders(order);
    return order;
  }

  Future<DeliveryOrder> cancel(String id, String reason) async {
    final order = (await _repo.cancel(id, reason)).getOrThrow();
    _patchOrderProviders(order);
    _ref.invalidate(
        ordersListProvider((scope: OrderScope.history, search: '')));
    return order;
  }

  Future<DeliveryOrder> rate(String id, int rating, String? comment) async {
    final order = (await _repo.rate(id, rating, comment)).getOrThrow();
    _ref.invalidate(orderProvider(id));
    return order;
  }

  Future<ChangeDropoffResult> changeDropoff(
    String id,
    ChangeDropoffRequest request,
  ) async {
    final result = (await _repo.changeDropoff(id, request)).getOrThrow();
    _patchOrderProviders(result.order);
    return result;
  }
}

final orderActionsProvider = Provider<OrderActions>(OrderActions.new);
