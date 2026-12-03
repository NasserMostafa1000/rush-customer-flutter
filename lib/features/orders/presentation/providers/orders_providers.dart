import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/env_config.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/network/dio_client.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/mock_orders_repository.dart';
import '../../data/repositories/orders_repository_impl.dart';
import '../../domain/entities/delivery_order.dart';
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

/// Adaptive tracking poll: faster while the rider is moving, slower when idle
/// or delivered — keeps thousands of concurrent customers from hammering API.
final trackingProvider =
    StreamProvider.autoDispose.family<TrackingInfo, String>((ref, id) async* {
  final repo = ref.watch(ordersRepositoryProvider);
  TrackingInfo? previous;
  var delay = const Duration(seconds: 3);

  while (true) {
    try {
      final result = await repo.tracking(id);
      final info = result.getOrThrow();
      yield info;

      final prev = previous;
      if (info.status == OrderStatus.delivered) {
        delay = const Duration(seconds: 30);
      } else if (prev != null &&
          prev.riderLat != null &&
          info.riderLat != null) {
        final moved = (prev.riderLat! - info.riderLat!).abs() > 0.00008 ||
            (prev.riderLng! - info.riderLng!).abs() > 0.00008;
        delay = moved
            ? const Duration(seconds: 2)
            : const Duration(seconds: 6);
      } else if (info.riderLat == null) {
        delay = const Duration(seconds: 5);
      } else {
        delay = const Duration(seconds: 3);
      }
      previous = info;
    } catch (e) {
      delay = const Duration(seconds: 8);
      rethrow;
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
    _ref.invalidate(ordersListProvider((scope: OrderScope.history, search: '')));
    return order;
  }

  Future<DeliveryOrder> rate(String id, int rating, String? comment) async {
    final order = (await _repo.rate(id, rating, comment)).getOrThrow();
    _ref.invalidate(orderProvider(id));
    return order;
  }
}

final orderActionsProvider = Provider<OrderActions>(OrderActions.new);
