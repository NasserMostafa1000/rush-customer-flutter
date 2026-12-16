import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Proves the user controls a phone number with a Firebase SMS code, without
/// touching the app's own sign-in (a separate Firebase app instance).
class PhoneCodeService {
  String? _verificationId;
  int? _resendToken;
  String? _autoToken;

  Future<FirebaseAuth> _auth() async {
    const name = 'phone-check';
    final app = Firebase.apps.any((a) => a.name == name)
        ? Firebase.app(name)
        : await Firebase.initializeApp(
            name: name,
            options: Firebase.app().options,
          );
    return FirebaseAuth.instanceFor(app: app);
  }

  /// UAE numbers as E.164: 0501234567 → +971501234567.
  static String e164(String raw) {
    var digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    digits = digits.replaceFirst(RegExp('^0+'), '');
    if (digits.length == 9 && digits.startsWith('5')) digits = '971$digits';
    return '+$digits';
  }

  /// Sends (or re-sends) the SMS. Completes when Firebase reports it sent.
  Future<void> send(String phone) async {
    final auth = await _auth();
    final done = Completer<void>();
    _autoToken = null;
    await auth.verifyPhoneNumber(
      phoneNumber: e164(phone),
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        // Instant verification (rare here): keep the token for confirm.
        _autoToken = await _tokenFrom(auth, credential);
        if (!done.isCompleted) done.complete();
      },
      verificationFailed: (e) {
        if (!done.isCompleted) done.completeError(e);
      },
      codeSent: (verificationId, resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        if (!done.isCompleted) done.complete();
      },
      codeAutoRetrievalTimeout: (verificationId) =>
          _verificationId = verificationId,
    );
    return done.future;
  }

  /// The token proving the receiver's phone got [code].
  Future<String> tokenFor(String code) async {
    final auto = _autoToken;
    if (auto != null) return auto;
    final id = _verificationId;
    if (id == null) {
      throw FirebaseAuthException(code: 'missing-verification-id');
    }
    final credential =
        PhoneAuthProvider.credential(verificationId: id, smsCode: code);
    return _tokenFrom(await _auth(), credential);
  }

  Future<String> _tokenFrom(
    FirebaseAuth auth,
    AuthCredential credential,
  ) async {
    final result = await auth.signInWithCredential(credential);
    final token = await result.user?.getIdToken();
    await auth.signOut();
    if (token == null || token.isEmpty) {
      throw FirebaseAuthException(code: 'missing-id-token');
    }
    return token;
  }
}

/// Mock/demo builds: no SMS; the server accepts its demo code outside production.
class DemoPhoneCodeService extends PhoneCodeService {
  @override
  Future<void> send(String phone) async {}

  @override
  Future<String> tokenFor(String code) async => code;
}
