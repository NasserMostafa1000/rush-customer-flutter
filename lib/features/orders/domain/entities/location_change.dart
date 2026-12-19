import 'package:equatable/equatable.dart';

import '../../../../core/utils/json_utils.dart';

/// Extra pricing shown when the customer changes drop-off after arrival.
class LocationChangePricing extends Equatable {
  const LocationChangePricing({
    this.extraKm,
    this.perKmRate,
    this.locationChangeFee,
    this.appCommissionShown,
    this.newSubtotal,
    this.newTotal,
  });

  final double? extraKm;
  final double? perKmRate;
  final double? locationChangeFee;
  final double? appCommissionShown;
  final double? newSubtotal;
  final double? newTotal;

  factory LocationChangePricing.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return const LocationChangePricing();
    return LocationChangePricing(
      extraKm: Json.toDoubleOrNull(json['extra_km']),
      perKmRate: Json.toDoubleOrNull(json['per_km_rate']),
      locationChangeFee: Json.toDoubleOrNull(json['location_change_fee']),
      appCommissionShown: Json.toDoubleOrNull(json['app_commission_shown']),
      newSubtotal: Json.toDoubleOrNull(json['new_subtotal']),
      newTotal: Json.toDoubleOrNull(json['new_total']),
    );
  }

  bool get hasEstimate =>
      locationChangeFee != null || extraKm != null || newTotal != null;

  @override
  List<Object?> get props => [
        extraKm,
        perKmRate,
        locationChangeFee,
        appCommissionShown,
        newSubtotal,
        newTotal,
      ];
}

/// Body for `PATCH /orders/{id}/dropoff`.
class ChangeDropoffRequest extends Equatable {
  const ChangeDropoffRequest({
    required this.dropoffLatitude,
    required this.dropoffLongitude,
    this.detailId,
    this.dropoffAddress,
    this.dropoffBuildingName,
    this.dropoffApartmentNumber,
    this.dropoffNotes,
  });

  final String? detailId;
  final double dropoffLatitude;
  final double dropoffLongitude;
  final String? dropoffAddress;
  final String? dropoffBuildingName;
  final String? dropoffApartmentNumber;
  final String? dropoffNotes;

  Map<String, dynamic> toJson() => {
        if (detailId != null && detailId!.isNotEmpty) 'detail_id': detailId,
        'dropoff_latitude': dropoffLatitude,
        'dropoff_longitude': dropoffLongitude,
        if (dropoffAddress != null && dropoffAddress!.isNotEmpty)
          'dropoff_address': dropoffAddress,
        if (dropoffBuildingName != null && dropoffBuildingName!.isNotEmpty)
          'dropoff_building_name': dropoffBuildingName,
        if (dropoffApartmentNumber != null &&
            dropoffApartmentNumber!.isNotEmpty)
          'dropoff_apartment_number': dropoffApartmentNumber,
        if (dropoffNotes != null && dropoffNotes!.isNotEmpty)
          'dropoff_notes': dropoffNotes,
      };

  @override
  List<Object?> get props => [
        detailId,
        dropoffLatitude,
        dropoffLongitude,
        dropoffAddress,
        dropoffBuildingName,
        dropoffApartmentNumber,
        dropoffNotes,
      ];
}
