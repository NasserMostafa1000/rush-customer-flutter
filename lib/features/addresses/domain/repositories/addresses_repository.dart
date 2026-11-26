import '../../../../core/utils/typedefs.dart';
import '../entities/saved_address.dart';

abstract interface class AddressesRepository {
  /// `GET /addresses`
  ResultFuture<List<SavedAddress>> list();

  /// `POST /addresses`
  ResultFuture<SavedAddress> add(SavedAddress address);

  /// `PATCH /addresses/{id}`
  ResultFuture<SavedAddress> update(SavedAddress address);

  /// `DELETE /addresses/{id}`
  ResultVoid delete(int id);
}
