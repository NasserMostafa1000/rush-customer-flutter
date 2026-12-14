import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

/// Result of asking the customer to pay a card order.
enum CardPaymentResult { paid, cancelled, failed, notNeeded }

/// Stripe PaymentSheet for card orders. The backend creates the
/// PaymentIntent with the order and confirms payment by webhook.
abstract final class CardPayment {
  /// `payment` object returned by `POST /orders` (client secret + key).
  static Map<String, dynamic>? lastCreated;

  static Future<CardPaymentResult> payLastCreated() async {
    final p = lastCreated;
    lastCreated = null;
    final secret = p?['client_secret'] as String?;
    final key = p?['publishable_key'] as String?;
    if (p == null ||
        p['method'] != 'card' ||
        p['status'] == 'paid' ||
        secret == null ||
        secret.contains('_fake') ||
        key == null ||
        key.isEmpty) {
      return CardPaymentResult.notNeeded;
    }
    try {
      if (Stripe.publishableKey != key) {
        Stripe.publishableKey = key;
        await Stripe.instance.applySettings();
      }
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: secret,
          merchantDisplayName: 'Rush',
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return CardPaymentResult.paid;
    } on StripeException catch (e) {
      debugPrint('Stripe: ${e.error.code} ${e.error.message}');
      return e.error.code == FailureCode.Canceled
          ? CardPaymentResult.cancelled
          : CardPaymentResult.failed;
    } on Object catch (e) {
      debugPrint('Stripe error: $e');
      return CardPaymentResult.failed;
    }
  }
}
