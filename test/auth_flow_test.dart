import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/core/errors/failures.dart';
import 'package:rush/core/localization/generated/app_localizations_en.dart';
import 'package:rush/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:rush/features/authentication/presentation/auth_messages.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('login errors tell a missing account from a driver account', () {
    expect(
      authFailureText(
        l10n,
        const ServerFailure(
          message: 'No account found for this phone. Register first.',
          code: 'account_not_found',
        ),
      ),
      l10n.accountNotFound,
    );
    expect(
      authFailureText(
        l10n,
        const ServerFailure(
          message: 'Enter your mobile number, then continue with Google.',
          code: 'phone_required',
        ),
      ),
      l10n.accountNotFoundGoogle,
    );
    expect(
      authFailureText(
        l10n,
        const AuthFailure(message: 'Unauthorized'),
      ),
      l10n.loginFailed,
    );
  });

  test('phone lookup reports a driver even when the API only returns exists',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      final body = jsonDecode(await utf8.decodeStream(request)) as Map;
      final role = body['user_type'];
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'exists': role == null || role == 'driver',
          }),
        );
      await request.response.close();
    });

    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:${server.port}'));
    final lookup =
        await AuthRemoteDataSource(dio).lookupPhone('+971501112233');
    expect(lookup.exists, isTrue);
    expect(lookup.isDriver, isTrue);
  });
}
