import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/saved_address.dart';
import '../../domain/repositories/addresses_repository.dart';
import '../datasources/places_catalog.dart';

SavedAddress _fromJson(Map<String, dynamic> j) {
  final label = AddressLabel.values.firstWhere(
    (l) => l.name == j['label'],
    orElse: () => AddressLabel.other,
  );
  return SavedAddress(
    id: Json.toInt(j['id']),
    label: label,
    address: (j['address'] ?? '').toString(),
    latitude: Json.toDouble(j['latitude']),
    longitude: Json.toDouble(j['longitude']),
    notes: Json.toStringOrNull(j['notes']),
    buildingName: (j['building_name'] ?? '').toString(),
    apartmentNumber: (j['apartment_number'] ?? '').toString(),
  );
}

Map<String, dynamic> _toJson(SavedAddress a) => {
      'label': a.label.name,
      'address': a.address,
      'latitude': a.latitude,
      'longitude': a.longitude,
      if (a.notes != null && a.notes!.isNotEmpty) 'notes': a.notes,
      if (a.buildingName.isNotEmpty) 'building_name': a.buildingName,
      if (a.apartmentNumber.isNotEmpty) 'apartment_number': a.apartmentNumber,
    };

/// Backend-backed repository (`/addresses`).
class AddressesRepositoryImpl implements AddressesRepository {
  const AddressesRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  ResultFuture<List<SavedAddress>> list() {
    return ResultMapper.guard(() async {
      final res = await _dio.get<Map<String, dynamic>>(ApiConstants.addresses);
      return Json.asMapList(res.data?['addresses']).map(_fromJson).toList();
    });
  }

  @override
  ResultFuture<SavedAddress> add(SavedAddress address) {
    return ResultMapper.guard(() async {
      final res = await _dio.post<Map<String, dynamic>>(
        ApiConstants.addresses,
        data: _toJson(address),
      );
      return _fromJson(Json.asMap(res.data?['address']));
    });
  }

  @override
  ResultFuture<SavedAddress> update(SavedAddress address) {
    return ResultMapper.guard(() async {
      final res = await _dio.patch<Map<String, dynamic>>(
        ApiConstants.address(address.id),
        data: _toJson(address),
      );
      return _fromJson(Json.asMap(res.data?['address']));
    });
  }

  @override
  ResultVoid delete(int id) {
    return ResultMapper.guard(() async {
      await _dio.delete<Map<String, dynamic>>(ApiConstants.address(id));
    });
  }
}

/// In-memory repository for `USE_MOCK=true`.
class MockAddressesRepository implements AddressesRepository {
  MockAddressesRepository() {
    _items.addAll([
      SavedAddress(
        id: 1,
        label: AddressLabel.home,
        address: PlacesCatalog.businessBay.address,
        latitude: PlacesCatalog.businessBay.latitude,
        longitude: PlacesCatalog.businessBay.longitude,
        notes: 'Tower 4, Apt 1203',
      ),
      SavedAddress(
        id: 2,
        label: AddressLabel.work,
        address: PlacesCatalog.difc.address,
        latitude: PlacesCatalog.difc.latitude,
        longitude: PlacesCatalog.difc.longitude,
        notes: 'Reception, 5th floor',
      ),
    ]);
  }

  final List<SavedAddress> _items = [];
  int _nextId = 3;

  @override
  ResultFuture<List<SavedAddress>> list() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return Right(List.unmodifiable(_items));
  }

  @override
  ResultFuture<SavedAddress> add(SavedAddress address) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final saved = SavedAddress(
      id: _nextId++,
      label: address.label,
      address: address.address,
      latitude: address.latitude,
      longitude: address.longitude,
      notes: address.notes,
    );
    _items.add(saved);
    return Right(saved);
  }

  @override
  ResultFuture<SavedAddress> update(SavedAddress address) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final i = _items.indexWhere((a) => a.id == address.id);
    if (i >= 0) _items[i] = address;
    return Right(address);
  }

  @override
  ResultVoid delete(int id) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _items.removeWhere((a) => a.id == id);
    return const Right(null);
  }
}
