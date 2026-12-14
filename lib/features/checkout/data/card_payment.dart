import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

/// Result of asking the customer to pay a card order.
enum CardPaymentResult { paid, cancelled, failed, notNeeded }

/// Stripe PaymentSheet for card orders. The backend creates the
/// PaymentIntent with the order and confirms payment by webhook.
abstract final class CardPayment {
  /// `payment` object returned by `POST /orders` (client secret + key).
  static Map<String, dynamic>? lastCreated;

  /// Why the last attempt failed (Stripe's own text), shown to the customer.
  static String? lastError;

  static String? _appliedKey;

  static Future<CardPaymentResult> payLastCreated() async {
    final p = lastCreated;
    lastCreated = null;
    lastError = null;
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
      // Reading Stripe.publishableKey before it is set throws
      // StripeConfigException, so remember the applied key ourselves.
      if (_appliedKey != key) {
        Stripe.publishableKey = key;
        // Bank pages (3-D Secure / OTP) opened outside the app return
        // through rush:// (registered in Info.plist); Stripe consumes the
        // URL itself, so the app's router never sees it.
        Stripe.urlScheme = 'rush';
        await Stripe.instance.applySettings();
        _appliedKey = key;
      }
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: secret,
          merchantDisplayName: 'Rush',
          // iOS needs it to come back from a bank page in Safari. Android runs
          // 3-D Secure in Stripe's own screen and returns by itself.
          returnURL: defaultTargetPlatform == TargetPlatform.iOS
              ? 'rush://stripe-redirect'
              : null,
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return CardPaymentResult.paid;
    } on StripeException catch (e) {
      debugPrint('Stripe: ${e.error.code} ${e.error.message}');
      lastError = e.error.localizedMessage ?? e.error.message;
      return e.error.code == FailureCode.Canceled
          ? CardPaymentResult.cancelled
          : CardPaymentResult.failed;
    } on Object catch (e) {
      debugPrint('Stripe error: $e');
      lastError = e.toString();
      return CardPaymentResult.failed;
    }
  }
}
