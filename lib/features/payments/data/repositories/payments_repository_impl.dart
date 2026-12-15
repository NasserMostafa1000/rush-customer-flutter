import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/helpers/result_mapper.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/entities/payment_card.dart';
import '../../domain/repositories/payments_repository.dart';

class PaymentsRepositoryImpl implements PaymentsRepository {
  const PaymentsRepositoryImpl(this._dio);

  final Dio _dio;

  List<PaymentCard> _list(Map<String, dynamic>? body) => [
        for (final c in Json.asMapList(body?['cards'])) PaymentCard.fromJson(c),
      ];

  @override
  ResultFuture<List<PaymentCard>> cards() => ResultMapper.guard(() async {
        final res =
            await _dio.get<Map<String, dynamic>>(ApiConstants.paymentMethods);
        return _list(res.data);
      });

  @override
  ResultFuture<CardSetup> startCardSetup() => ResultMapper.guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          ApiConstants.paymentMethodsSetup,
          data: {'consent': true},
        );
        final j = res.data ?? const {};
        return CardSetup(
          setupIntentId: '${j['setup_intent_id']}',
          clientSecret: '${j['client_secret']}',
          publishableKey: '${j['publishable_key'] ?? ''}',
        );
      });

  @override
  ResultFuture<PaymentCard> confirmCardSetup(String setupIntentId) =>
      ResultMapper.guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          ApiConstants.paymentMethods,
          data: {'setup_intent_id': setupIntentId},
        );
        return PaymentCard.fromJson(Json.asMap(res.data?['card']));
      });

  @override
  ResultVoid removeCard(String id) => ResultMapper.guard(() async {
        await _dio.delete<Map<String, dynamic>>(
          ApiConstants.paymentMethod(id),
        );
      });

  @override
  ResultVoid setDefault(String id) => ResultMapper.guard(() async {
        await _dio.post<Map<String, dynamic>>(
          ApiConstants.paymentMethodDefault(id),
        );
      });
}
