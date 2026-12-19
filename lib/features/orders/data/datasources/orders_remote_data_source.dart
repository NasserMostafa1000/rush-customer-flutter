import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/location_change.dart';
import '../../domain/repositories/orders_repository.dart';
import '../models/order_model.dart';

/// Rush-Backend order mutations and detail fetches.
class OrdersRemoteDataSource {
  const OrdersRemoteDataSource(this._dio);

  final Dio _dio;

  Future<DeliveryOrder> fetchOrder(String id) async {
    final res = await _dio.get<Map<String, dynamic>>(ApiConstants.order(id));
    return OrderModel.fromJson(Json.asMap(res.data?['order']));
  }

  Future<ChangeDropoffResult> changeDropoff(
    String id,
    ChangeDropoffRequest request,
  ) async {
    final res = await _dio.patch<Map<String, dynamic>>(
      ApiConstants.orderDropoff(id),
      data: request.toJson(),
    );
    final body = res.data ?? <String, dynamic>{};
    return (
      order: OrderModel.fromJson(Json.asMap(body['order'])),
      locationChange: LocationChangePricing.fromJson(
        Json.asMap(body['location_change']),
      ),
    );
  }
}
