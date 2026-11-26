import 'package:equatable/equatable.dart';

import '../../../../shared/models/place.dart';

enum AddressLabel { home, work, other }

class SavedAddress extends Equatable {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.notes,
  });

  final int id;
  final AddressLabel label;
  final String address;
  final double latitude;
  final double longitude;
  final String? notes;

  Place toPlace() => Place(
        name: label.name,
        address: address,
        latitude: latitude,
        longitude: longitude,
      );

  SavedAddress copyWith({
    AddressLabel? label,
    String? address,
    double? latitude,
    double? longitude,
    String? notes,
  }) {
    return SavedAddress(
      id: id,
      label: label ?? this.label,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [id, label, address, latitude, longitude, notes];
}
