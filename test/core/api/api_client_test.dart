import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:curator/core/api/api_client.dart';
import 'package:curator/core/api/api_exception.dart';

import '../../fakes/fake_secure_store.dart';

final uri = Uri.https('example.test', '/things/1');

ApiClient clientAnswering(int status, String body) {
  return ApiClient(
    MockClient((request) async => http.Response(body, status)),
    host: 'example.test',
  );
}

void main() {
  group('ApiClient maps the status', () {
    test('401 → UnauthorizedException', () async {
      final api = clientAnswering(401, '{}');
      await expectLater(api.get(uri), throwsA(isA<UnauthorizedException>()));
    });

    test('404 → NotFoundException', () async {
      final api = clientAnswering(404, '{"error":"gone"}');
      await expectLater(api.get(uri), throwsA(isA<NotFoundException>()));
    });

    test('400 → RequestRejectedException with the status', () async {
      final api = clientAnswering(400, '{}');
      await expectLater(
        api.get(uri),
        throwsA(
          isA<RequestRejectedException>().having(
            (e) => e.status,
            'status',
            400,
          ),
        ),
      );
    });

    test('500 → ServerException with the status', () async {
      final api = clientAnswering(500, 'oops');
      await expectLater(
        api.get(uri),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('200 that is not JSON → BadResponseException', () async {
      final api = clientAnswering(200, '<html>');
      await expectLater(api.get(uri), throwsA(isA<BadResponseException>()));
    });
  });

  test('SocketException → NoConnectionException', () async {
    final api = ApiClient(
      MockClient((request) async => throw const SocketException('down')),
      host: 'example.test',
    );
    await expectLater(api.get(uri), throwsA(isA<NoConnectionException>()));
  });

  test('the Bearer header comes from the secure store', () async {
    String? sent;
    final api = ApiClient(
      MockClient((request) async {
        sent = request.headers['Authorization'];
        return http.Response('{}', 200);
      }),
      host: 'example.test',
      store: FakeSecureStore(token: 'tok_1'),
    );

    await api.get(uri);

    expect(sent, 'Bearer tok_1');
  });

  test('create expects 201', () async {
    final api = clientAnswering(200, '{}');
    await expectLater(
      api.post(uri, {'a': 1}),
      throwsA(isA<BadResponseException>()),
    );
  });
}
