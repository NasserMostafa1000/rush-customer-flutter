import 'package:dio/dio.dart';

import '../../../core/errors/exceptions.dart';
import '../../../core/localization/tr.dart';

String apiError(Object e) {
  if (e is DioException && e.error is ServerException) {
    return (e.error! as ServerException).message;
  }
  if (e is ServerException) return e.message;
  return tr('Something went wrong. Please try again.');
}

Map<String, dynamic> apiData(Response<dynamic> r, String key) {
  var body = r.data;
  if (body is Map && body['data'] is Map) body = body['data'];
  if (body is Map && body[key] is Map) {
    return Map<String, dynamic>.from(body[key] as Map);
  }
  return body is Map ? Map<String, dynamic>.from(body) : <String, dynamic>{};
}
