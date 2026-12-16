import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/delivery_service.dart';
import '../../domain/pricing_defaults.dart';

/// Maps Rush-Backend catalog JSON → domain entities.
abstract final class CatalogMapper {
  static DeliveryService service(Map<String, dynamic> json) {
    final id = Json.toInt(json['id']);
    final fallback = PricingDefaults.forKind(ServiceKind.fromId(id));
    return DeliveryService(
      id: id,
      name: (json['name'] ?? fallback.name).toString(),
      standardPrice:
          Json.toDouble(json['standard_price'], fallback.standardPrice),
      carPricePerKm: Json.toDouble(
        json['car_price_per_km'],
        Json.toDouble(json['standard_price'], fallback.carPricePerKm),
      ),
      currency: (json['currency'] ?? 'AED').toString(),
      minOrderFee: Json.toDouble(json['min_order_fee'], 0),
      appCommission: Json.toDouble(json['app_commission'], 5),
      rushFee: Json.toDouble(json['rush_fee'], 0),
    );
  }

  static TransportationOption transportation(Map<String, dynamic> json) {
    final code = (json['code'] ?? '').toString();
    final type = VehicleType.tryParse(code);
    final fallback = type == null ? 0.0 : PricingDefaults.surchargeFor(type);
    return TransportationOption(
      id: Json.toInt(json['id']),
      code: code,
      label: (json['label'] ?? code).toString(),
      surchargePrice: Json.toDouble(json['surcharge_price'], fallback),
      currency: (json['currency'] ?? 'AED').toString(),
    );
  }

  static LoyaltySettings loyalty(Map<String, dynamic>? root) {
    final raw = root ?? const <String, dynamic>{};
    final nested = raw['loyalty'];
    final json = nested is Map
        ? Map<String, dynamic>.from(nested)
        : Map<String, dynamic>.from(raw);
    return LoyaltySettings(
      aedPerPoint: Json.toDouble(
        json['aed_per_point'],
        LoyaltySettings.fallback.aedPerPoint,
      ),
      inviteRewardPoints: Json.toInt(json['invite_reward_points']),
      minCompletedOrdersForInvite:
          Json.toInt(json['min_completed_orders_for_invite']),
    );
  }
}
