import 'dart:io';

import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'google_sign_in.dart';

/// Sign in with Apple is offered on iPhone (Apple's native sheet).
bool get appleSignInSupported => Platform.isIOS;

/// Returns null when the user closes the Apple sheet. Apple shares the
/// name only on the very first sign-in, so it is passed along when present.
Future<GoogleSignInResult?> signInWithApple() async {
  try {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final token = credential.identityToken;
    if (token == null || token.isEmpty) {
      throw StateError('Apple did not return an identity token');
    }
    final name = [credential.givenName, credential.familyName]
        .where((p) => p != null && p.trim().isNotEmpty)
        .join(' ');
    return GoogleSignInResult(
      idToken: token,
      email: credential.email,
      name: name.isEmpty ? null : name,
    );
  } on SignInWithAppleAuthorizationException catch (e) {
    if (e.code == AuthorizationErrorCode.canceled) return null;
    rethrow;
  }
}
