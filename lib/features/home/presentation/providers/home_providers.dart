import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/cache/memory_cache_provider.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/repositories/catalog_repository_impl.dart';
import '../../domain/entities/delivery_service.dart';
import '../../domain/repositories/catalog_repository.dart';

export '../../domain/entities/delivery_service.dart';
export '../../domain/pricing_defaults.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  if (EnvConfig.useMock) return const MockCatalogRepository();
  return CatalogRepositoryImpl(
    ref.watch(dioProvider),
    cache: ref.watch(memoryCacheProvider),
  );
});

/// Drop warm catalog memory (e.g. after pull-to-refresh / known admin change).
final catalogActionsProvider = Provider<CatalogActions>((ref) {
  return CatalogActions(ref);
});

class CatalogActions {
  CatalogActions(this._ref);

  final Ref _ref;

  void invalidateMemory() {
    final repo = _ref.read(catalogRepositoryProvider);
    if (repo is CatalogRepositoryImpl) {
      repo.invalidate();
    }
    _ref.invalidate(servicesProvider);
    _ref.invalidate(transportationsProvider);
    _ref.invalidate(loyaltySettingsProvider);
  }
}

/// Admin service prices. Falls back to [PricingDefaults] if the API fails
/// or takes longer than 2s (keeps create-order from blocking on a slow host).
final servicesProvider = FutureProvider<List<DeliveryService>>((ref) async {
  try {
    final result = await ref
        .watch(catalogRepositoryProvider)
        .services()
        .timeout(const Duration(seconds: 2));
    return await result.fold(
      (_) async => PricingDefaults.allServices(),
      (v) async => v,
    );
  } on Object {
    return PricingDefaults.allServices();
  }
});

/// Vehicle surcharges (`car` / `motorcycle`).
final transportationsProvider =
    FutureProvider<List<TransportationOption>>((ref) async {
  try {
    final result = await ref
        .watch(catalogRepositoryProvider)
        .transportations()
        .timeout(const Duration(seconds: 2));
    return await result.fold(
      (_) async => PricingDefaults.vehicles(),
      (v) async => v,
    );
  } on Object {
    return PricingDefaults.vehicles();
  }
});

/// Loyalty AED-per-point settings.
final loyaltySettingsProvider = FutureProvider<LoyaltySettings>((ref) async {
  try {
    final result = await ref
        .watch(catalogRepositoryProvider)
        .loyalty()
        .timeout(const Duration(seconds: 2));
    return await result.fold(
      (_) async => LoyaltySettings.fallback,
      (v) async => v,
    );
  } on Object {
    return LoyaltySettings.fallback;
  }
});

/// Surcharge lookup used by [CalculatePrice] and vehicle cards.
final vehicleSurchargeMapProvider = Provider<Map<VehicleType, double>>((ref) {
  final list = ref.watch(transportationsProvider).asData?.value;
  final map = Map<VehicleType, double>.from(PricingDefaults.vehicleSurcharges);
  if (list == null) return map;
  for (final t in list) {
    final type = t.vehicleType ?? VehicleType.tryParse(t.code);
    if (type != null) map[type] = t.surchargePrice;
  }
  return map;
});
