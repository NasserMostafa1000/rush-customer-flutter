import '../../../../core/utils/typedefs.dart';
import '../entities/delivery_order.dart';
import '../entities/location_change.dart';

/// `PATCH /orders/{id}/dropoff` response payload.
typedef ChangeDropoffResult = ({
  DeliveryOrder order,
  LocationChangePricing locationChange,
});

abstract interface class OrdersRepository {
  /// `GET /orders?scope=&search=`
  ResultFuture<List<DeliveryOrder>> list({OrderScope? scope, String? search});

  /// `GET /orders/{id}`
  ResultFuture<DeliveryOrder> get(String id);

  /// `GET /orders/{id}/tracking`
  ResultFuture<TrackingInfo> tracking(String id);

  /// `POST /orders`
  ResultFuture<DeliveryOrder> create(CreateOrderRequest request);

  /// `POST /orders/{id}/cancel`
  ResultFuture<DeliveryOrder> cancel(String id, String reason);

  /// `POST /orders/{id}/rate`
  ResultFuture<DeliveryOrder> rate(String id, int rating, String? comment);

  /// `PATCH /orders/{id}/dropoff`
  ResultFuture<ChangeDropoffResult> changeDropoff(
    String id,
    ChangeDropoffRequest request,
  );
}
