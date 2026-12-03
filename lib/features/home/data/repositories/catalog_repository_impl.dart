import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/cache/memory_cache.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/delivery_service.dart';
import '../../domain/pricing_defaults.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../mappers/catalog_mapper.dart';

export '../../domain/pricing_defaults.dart';

/// Live catalog from Rush-Backend (`/services`, `/transportations`, `/loyalty`).
///
/// Uses process [MemoryCache] so prices are not re-fetched every screen open.
/// Call [invalidate] after knowing admin changed catalog (or pull-to-refresh).
class CatalogRepositoryImpl implements CatalogRepository {
  CatalogRepositoryImpl(this._dio, {MemoryCache? cache})
      : _cache = cache ?? MemoryCache();

  final Dio _dio;
  final MemoryCache _cache;

  static const _servicesKey = 'catalog:services';
  static const _transportationsKey = 'catalog:transportations';
  static const _loyaltyKey = 'catalog:loyalty';

  void invalidate({bool services = true, bool transportations = true, bool loyalty = true}) {
    if (services) _cache.forget(_servicesKey);
    if (transportations) _cache.forget(_transportationsKey);
    if (loyalty) _cache.forget(_loyaltyKey);
  }

  @override
  ResultFuture<List<DeliveryService>> services() {
    return ResultMapper.guard(() async {
      final hit = _cache.get<List<DeliveryService>>(_servicesKey);
      if (hit != null) return hit;

      final res = await _dio.get<Map<String, dynamic>>(ApiConstants.services);
      final list = Json.asMapList(res.data?['services']);
      final mapped = list.isEmpty
          ? PricingDefaults.allServices()
          : list.map(CatalogMapper.service).toList();
      _cache.put(_servicesKey, mapped);
      return mapped;
    });
  }

  @override
  ResultFuture<List<TransportationOption>> transportations() {
    return ResultMapper.guard(() async {
      final hit = _cache.get<List<TransportationOption>>(_transportationsKey);
      if (hit != null) return hit;

      final res =
          await _dio.get<Map<String, dynamic>>(ApiConstants.transportations);
      final list = Json.asMapList(res.data?['transportations']);
      final mapped = list.isEmpty
          ? PricingDefaults.vehicles()
          : list.map(CatalogMapper.transportation).toList();
      _cache.put(_transportationsKey, mapped);
      return mapped;
    });
  }

  @override
  ResultFuture<LoyaltySettings> loyalty() {
    return ResultMapper.guard(() async {
      final hit = _cache.get<LoyaltySettings>(_loyaltyKey);
      if (hit != null) return hit;

      final res = await _dio.get<Map<String, dynamic>>(ApiConstants.loyalty);
      final mapped = CatalogMapper.loyalty(res.data);
      _cache.put(_loyaltyKey, mapped);
      return mapped;
    });
  }
}

/// Seed catalog for `--dart-define=USE_MOCK=true`.
class MockCatalogRepository implements CatalogRepository {
  const MockCatalogRepository();

  @override
  ResultFuture<List<DeliveryService>> services() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return Right(PricingDefaults.allServices());
  }

  @override
  ResultFuture<List<TransportationOption>> transportations() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return Right(PricingDefaults.vehicles());
  }

  @override
  ResultFuture<LoyaltySettings> loyalty() async {
    return const Right(LoyaltySettings.fallback);
  }
}
