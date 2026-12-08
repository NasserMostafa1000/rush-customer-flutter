import 'package:equatable/equatable.dart';

/// One place the driver visits, in the server's order. The driver app follows
/// the same list, so the customer sees exactly where the driver is heading.
class TripStop extends Equatable {
  const TripStop({
    required this.isPickup,
    required this.index,
    required this.total,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    this.done = false,
    this.doneAt,
  });

  final bool isPickup;

  /// 1-based position among stops of the same kind.
  final int index;
  final int total;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final bool done;
  final DateTime? doneAt;

  @override
  List<Object?> get props => [isPickup, index, total, name, done];
}
