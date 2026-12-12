import 'dart:math' as math;

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/geo_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../../../shared/models/place.dart';
import '../../../addresses/data/datasources/places_catalog.dart';
import '../../../home/domain/entities/delivery_service.dart';
import '../../domain/entities/delivery_order.dart';
import '../../domain/entities/location_change.dart';
import '../../domain/repositories/orders_repository.dart';

part 'mock_orders_repository_impl.dart';
part 'mock_orders_seed.dart';

class _MockEntry {
  _MockEntry(this.order, {required this.startedAt, required this.auto});

  DeliveryOrder order;
  final DateTime startedAt;

  /// Newly created orders advance through statuses automatically for demos.
  final bool auto;
}
