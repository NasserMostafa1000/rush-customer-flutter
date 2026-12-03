import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:rush/features/authentication/domain/entities/app_user.dart';

void main() {
  test('store sign-up uploads the licence photo and number', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final dir = await Directory.systemTemp.createTemp('licence');
    addTearDown(() async {
      await server.close(force: true);
      await dir.delete(recursive: true);
    });
    final photo = File('${dir.path}/licence.jpg')
      ..writeAsStringSync('PHOTO-BYTES');

    late ContentType? type;
    late String body;
    server.listen((request) async {
      type = request.headers.contentType;
      body = await utf8.decodeStream(request);
      request.response
        ..statusCode = 201
        ..headers.contentType = ContentType.json
        ..write('{"token":"t","user":{"id":"1","name":"Shop"}}');
      await request.response.close();
    });

    // Same default header as DioClient, which must not break multipart.
    final dio = Dio(
      BaseOptions(
        baseUrl: 'http://127.0.0.1:${server.port}',
        headers: {'Content-Type': 'application/json'},
      ),
    );
    await AuthRemoteDataSource(dio).register(
      provider: AuthProvider.phone,
      name: 'Shop',
      phone: '+971501112222',
      userType: UserType.store,
      licenseNumber: 'DED-778899',
      licensePhotoPath: photo.path,
    );

    expect(type?.mimeType, 'multipart/form-data');
    expect(body, contains('name="license_image"; filename="licence.jpg"'));
    expect(body, contains('PHOTO-BYTES'));
    expect(body, contains('DED-778899'));
  });
}
