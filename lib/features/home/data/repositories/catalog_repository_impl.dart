import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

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
class CatalogRepositoryImpl implements CatalogRepository {
  const CatalogRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  ResultFuture<List<DeliveryService>> services() {
    return ResultMapper.guard(() async {
      final res = await _dio.get<Map<String, dynamic>>(ApiConstants.services);
      final list = Json.asMapList(res.data?['services']);
      if (list.isEmpty) return PricingDefaults.allServices();
      return list.map(CatalogMapper.service).toList();
    });
  }

  @override
  ResultFuture<List<TransportationOption>> transportations() {
    return ResultMapper.guard(() async {
      final res =
          await _dio.get<Map<String, dynamic>>(ApiConstants.transportations);
      final list = Json.asMapList(res.data?['transportations']);
      if (list.isEmpty) return PricingDefaults.vehicles();
      return list.map(CatalogMapper.transportation).toList();
    });
  }

  @override
  ResultFuture<LoyaltySettings> loyalty() {
    return ResultMapper.guard(() async {
      final res = await _dio.get<Map<String, dynamic>>(ApiConstants.loyalty);
      return CatalogMapper.loyalty(res.data);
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
