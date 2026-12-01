import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Resposta programada (ou erro de conexão, quando [statusCode] é nulo).
typedef FakeReply = ({int? statusCode, Object? body});

/// Adapter HTTP falso: devolve as respostas da fila [replies] em ordem e
/// registra as requisições recebidas para verificação nos testes.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.replies);

  final List<FakeReply> replies;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = replies.removeAt(0);
    final statusCode = reply.statusCode;
    if (statusCode == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
