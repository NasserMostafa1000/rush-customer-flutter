import '../../../../core/utils/typedefs.dart';
import '../entities/delivery_service.dart';

abstract interface class CatalogRepository {
  /// `GET /services` — base standard / rush prices.
  ResultFuture<List<DeliveryService>> services();

  /// `GET /transportations` — car / motorcycle surcharges.
  ResultFuture<List<TransportationOption>> transportations();

  /// `GET /loyalty` — AED per loyalty point.
  ResultFuture<LoyaltySettings> loyalty();
}
