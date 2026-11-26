import '../../../../core/utils/typedefs.dart';
import '../entities/payment_card.dart';

/// Saved payment methods.
///
/// The Rush backend settles card payments through its payment gateway when an
/// order is created, so only an in-memory implementation exists for now.
abstract interface class PaymentsRepository {
  ResultFuture<List<PaymentCard>> cards();

  ResultFuture<PaymentCard> addCard(PaymentCard card);

  ResultVoid removeCard(String id);

  ResultVoid setDefault(String id);
}
