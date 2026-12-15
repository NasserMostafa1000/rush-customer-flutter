import 'dart:convert';

import 'package:dio/dio.dart';

/// One server-sent event from the assistant stream.
class AssistantEvent {
  const AssistantEvent(this.name, this.data);

  final String name;
  final Map<String, dynamic> data;
}

/// Talks to `/agent/messages` (our server adds the D-INDEX key and the
/// signed-in customer) and yields the streamed events.
class AssistantClient {
  const AssistantClient(this._dio);

  final Dio _dio;

  Stream<AssistantEvent> send({
    String? message,
    String? conversationId,
    Map<String, dynamic>? confirmation,
  }) async* {
    final res = await _dio.post<ResponseBody>(
      '/agent/messages',
      data: {
        if (message != null) 'message': message,
        if (conversationId != null) 'conversationId': conversationId,
        if (confirmation != null) 'confirmation': confirmation,
      },
      options: Options(
        responseType: ResponseType.stream,
        headers: {'Accept': 'text/event-stream'},
        receiveTimeout: const Duration(minutes: 5),
      ),
    );
    final body = res.data;
    if (body == null) return;
    var buffer = '';
    await for (final chunk
        in body.stream.cast<List<int>>().transform(utf8.decoder)) {
      buffer += chunk.replaceAll('\r\n', '\n');
      var end = buffer.indexOf('\n\n');
      while (end >= 0) {
        final block = buffer.substring(0, end);
        buffer = buffer.substring(end + 2);
        end = buffer.indexOf('\n\n');
        String? name;
        final data = StringBuffer();
        for (final line in block.split('\n')) {
          if (line.startsWith('event:')) {
            name = line.substring(6).trim();
          } else if (line.startsWith('data:')) {
            if (data.isNotEmpty) data.write('\n');
            data.write(line.substring(5).trimLeft());
          }
        }
        if (name == null || data.isEmpty) continue;
        try {
          final decoded = jsonDecode(data.toString());
          if (decoded is Map<String, dynamic>) {
            yield AssistantEvent(name, decoded);
          }
        } catch (_) {
          // Ignore a broken event.
        }
      }
    }
  }
}
