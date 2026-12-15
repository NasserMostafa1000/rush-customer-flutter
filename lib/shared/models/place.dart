import 'package:equatable/equatable.dart';

/// A geographic point with a human-readable address.
///
/// Used for pickup / drop-off locations and saved addresses.
class Place extends Equatable {
  const Place({
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.buildingName = '',
    this.apartmentNumber = '',
    this.placeType = '',
  });

  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final String buildingName;
  final String apartmentNumber;

  /// `home` or `work` (empty when not chosen). For work the
  /// [apartmentNumber] is the office number.
  final String placeType;

  /// Address line including building / apartment when present.
  String get fullAddress {
    final parts = <String>[
      if (buildingName.trim().isNotEmpty) buildingName.trim(),
      if (apartmentNumber.trim().isNotEmpty)
        '${placeType == 'work' ? 'Office' : 'Apt'} ${apartmentNumber.trim()}',
      address.trim(),
    ];
    return parts.where((p) => p.isNotEmpty).join(', ');
  }

  Place copyWith({
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    String? buildingName,
    String? apartmentNumber,
    String? placeType,
  }) {
    return Place(
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      buildingName: buildingName ?? this.buildingName,
      apartmentNumber: apartmentNumber ?? this.apartmentNumber,
      placeType: placeType ?? this.placeType,
    );
  }

  @override
  List<Object?> get props => [
        name,
        address,
        latitude,
        longitude,
        buildingName,
        apartmentNumber,
        placeType,
      ];
}
