import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../checkout/data/card_payment.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/location_change.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_data_source.dart';
import '../models/order_model.dart';

/// Backend-backed [OrdersRepository] (Rush-Backend `/orders`).
class OrdersRepositoryImpl implements OrdersRepository {
  OrdersRepositoryImpl(Dio dio)
      : _dio = dio,
        _remote = OrdersRemoteDataSource(dio);

  final Dio _dio;
  final OrdersRemoteDataSource _remote;

  @override
  ResultFuture<List<DeliveryOrder>> list({OrderScope? scope, String? search}) {
    return ResultMapper.guard(() async {
      final res = await _dio.get<Map<String, dynamic>>(
        ApiConstants.orders,
        queryParameters: {
          if (scope != null) 'scope': scope.name,
          if (search != null && search.trim().isNotEmpty)
            'search': search.trim(),
          'per_page': 50,
        },
      );
      return Json.asMapList(res.data?['orders'])
          .map(OrderModel.fromJson)
          .toList();
    });
  }

  @override
  ResultFuture<DeliveryOrder> get(String id) {
    return ResultMapper.guard(() => _fetch(id));
  }

  Future<DeliveryOrder> _fetch(String id) => _remote.fetchOrder(id);

  @override
  ResultFuture<TrackingInfo> tracking(String id) {
    return ResultMapper.guard(() async {
      final res =
          await _dio.get<Map<String, dynamic>>(ApiConstants.orderTracking(id));
      return OrderModel.trackingFromJson(Json.asMap(res.data?['tracking']));
    });
  }

  @override
  ResultFuture<DeliveryOrder> create(CreateOrderRequest request) {
    return ResultMapper.guard(() async {
      final json = OrderModel.requestToJson(request);
      final invoice = request.invoicePhotoPath;
      final res = await _dio.post<Map<String, dynamic>>(
        ApiConstants.orders,
        // Files need multipart; the backend accepts `details` as a JSON string.
        data: invoice == null
            ? json
            : FormData.fromMap({
                ...json,
                'details': jsonEncode(json['details']),
                'invoice_image': await MultipartFile.fromFile(invoice),
              }),
        options: invoice == null
            ? null
            : Options(contentType: Headers.multipartFormDataContentType),
      );
      final body = res.data ?? <String, dynamic>{};
      CardPayment.lastCreated =
          body['payment'] is Map ? Json.asMap(body['payment']) : null;
      return OrderModel.fromJson(Json.asMap(body['order'] ?? body));
    });
  }

  @override
  ResultFuture<DeliveryOrder> cancel(String id, String reason) {
    return ResultMapper.guard(() async {
      await _dio.post<Map<String, dynamic>>(
        ApiConstants.orderCancel(id),
        data: {'cancellation_reason': reason},
      );
      return _fetch(id);
    });
  }

  @override
  ResultFuture<DeliveryOrder> rate(String id, int rating, String? comment) {
    return ResultMapper.guard(() async {
      await _dio.post<Map<String, dynamic>>(
        ApiConstants.orderRate(id),
        data: {
          'rating': rating,
          if (comment != null && comment.isNotEmpty) 'comment': comment,
        },
      );
      return _fetch(id);
    });
  }

  @override
  ResultFuture<ChangeDropoffResult> changeDropoff(
    String id,
    ChangeDropoffRequest request,
  ) {
    return ResultMapper.guard(() => _remote.changeDropoff(id, request));
  }
}
