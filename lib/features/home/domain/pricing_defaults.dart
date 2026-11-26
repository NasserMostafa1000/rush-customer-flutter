import 'entities/delivery_service.dart';

/// Offline / fallback AED **per-km** rates aligned with Rush-Backend seeds.
///
/// Admin `standard_price` / `rushing_time_price` are rates **per kilometre**.
/// Keep in sync with:
/// - `Rush-Backend` services catalog
/// - `service_transportations.surcharge_price`
abstract final class PricingDefaults {
  static const Map<ServiceKind, (double standard, double rush)> prices = {
    ServiceKind.sendPackage: (15, 25),
    ServiceKind.receivePackage: (15, 25),
    ServiceKind.personalShopping: (30, 40),
    ServiceKind.requestDelivery: (30, 45),
  };

  static const Map<ServiceKind, String> names = {
    ServiceKind.sendPackage: 'Send a package',
    ServiceKind.receivePackage: 'Receive a package',
    ServiceKind.personalShopping: 'Personal shopping',
    ServiceKind.requestDelivery: 'Request Delivery',
  };

  static const Map<VehicleType, double> vehicleSurcharges = {
    VehicleType.motorcycle: 0,
    VehicleType.car: 5,
  };

  static DeliveryService forKind(ServiceKind kind) => DeliveryService(
        id: kind.id,
        name: names[kind]!,
        standardPrice: prices[kind]!.$1,
        rushPrice: prices[kind]!.$2,
      );

  static List<DeliveryService> allServices() =>
      ServiceKind.values.map(forKind).toList();

  /// Prefer [allServices]; kept for older call sites.
  static List<DeliveryService> all() => allServices();

  static List<TransportationOption> vehicles() => [
        for (final type in VehicleType.values)
          TransportationOption(
            id: type == VehicleType.car ? 1 : 2,
            code: type.code,
            label: type == VehicleType.car ? 'Car' : 'Motorcycle',
            surchargePrice: vehicleSurcharges[type]!,
          ),
      ];

  static double surchargeFor(VehicleType type) =>
      vehicleSurcharges[type] ?? 0;
}
