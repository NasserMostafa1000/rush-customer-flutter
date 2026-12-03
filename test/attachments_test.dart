import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rush/features/orders/data/repositories/orders_repository_impl.dart';
import 'package:rush/features/orders/domain/entities/delivery_order.dart';
import 'package:rush/features/support/data/repositories/support_repository_impl.dart';
import 'package:rush/features/support/domain/entities/support_ticket.dart';

void main() {
  late HttpServer server;
  late Directory dir;
  late File photo;
  late Dio dio;
  ContentType? type;
  var body = '';

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('attachments');
    photo = File('${dir.path}/photo.jpg')..writeAsStringSync('PHOTO-BYTES');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      type = request.headers.contentType;
      body = await utf8.decodeStream(request);
      request.response
        ..statusCode = 201
        ..headers.contentType = ContentType.json
        ..write('{"ticket":{"id":"RST-1"},"order":{"id":"RSH-1"}}');
      await request.response.close();
    });
    dio = Dio(
      BaseOptions(
        baseUrl: 'http://127.0.0.1:${server.port}',
        headers: {'Content-Type': 'application/json'},
      ),
    );
  });

  tearDown(() async {
    await server.close(force: true);
    await dir.delete(recursive: true);
  });

  CreateOrderRequest order({String? invoice}) => CreateOrderRequest(
        serviceId: 3,
        serviceName: 'Personal shopping',
        stops: const [],
        paymentMethod: PaymentMethod.card,
        payer: Payer.sender,
        subtotal: 50,
        discount: 0,
        tip: 0,
        total: 50,
        invoicePhotoPath: invoice,
      );

  test('support ticket uploads its attachment', () async {
    final result = await SupportRepositoryImpl(dio).create(
      CreateTicketRequest(
        issueType: IssueType.payment,
        subject: 'Charged twice',
        description: 'Details of the problem',
        attachmentPath: photo.path,
      ),
    );

    expect(result.isRight(), isTrue);
    expect(type?.mimeType, 'multipart/form-data');
    expect(body, contains('name="attachment"; filename="photo.jpg"'));
    expect(body, contains('PHOTO-BYTES'));
  });

  test('order with an invoice uploads it with JSON details', () async {
    await OrdersRepositoryImpl(dio).create(order(invoice: photo.path));

    expect(type?.mimeType, 'multipart/form-data');
    expect(body, contains('name="invoice_image"; filename="photo.jpg"'));
    expect(body, contains('PHOTO-BYTES'));
    expect(body, matches(RegExp(r'name="details"\s+\[\]')));
  });

  test('order without an invoice stays plain JSON', () async {
    await OrdersRepositoryImpl(dio).create(order());

    expect(type?.mimeType, 'application/json');
    expect((jsonDecode(body) as Map)['details'], isEmpty);
  });
}
