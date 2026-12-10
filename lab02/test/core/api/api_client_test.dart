import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:lab02/core/api/api_client.dart';
import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/core/storage/in_memory_secure_store.dart';
import 'package:lab02/core/storage/secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient clientWith(
  MockClientHandler handler, {
  SecureStore? store,
  Duration timeout = const Duration(seconds: 10),
}) => ApiClient(
  MockClient(handler),
  host: 'api.test',
  store: store ?? InMemorySecureStore(),
  timeout: timeout,
);

http.Response json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  group('ApiClient success', () {
    test('GET decodes JSON and builds an https URL with the query', () async {
      late Uri seen;
      final client = clientWith((request) async {
        seen = request.url;
        return json([
          {'a': 1},
        ]);
      });

      final result = await client.get(
        '/v3.1/name/kaz',
        query: {'fields': 'name'},
      );

      expect(result, [
        {'a': 1},
      ]);
      expect(seen.toString(), 'https://api.test/v3.1/name/kaz?fields=name');
    });

    test(
      'an explicit http scheme builds an http URL (local mock, debug)',
      () async {
        late Uri seen;
        final client = ApiClient(
          MockClient((request) async {
            seen = request.url;
            return json([]);
          }),
          host: '10.0.2.2',
          store: InMemorySecureStore(),
          scheme: 'http',
          port: 3000,
        );

        await client.get('/trips');

        expect(seen.scheme, 'http');
        expect(seen.host, '10.0.2.2');
        expect(seen.port, 3000);
        expect(seen.path, '/trips');
      },
    );

    test(
      'POST sends JSON with Content-Type and returns the 201 body',
      () async {
        late http.Request seen;
        final client = clientWith((request) async {
          seen = request;
          return json({'id': '7'}, 201);
        });

        final result = await client.post('/trips', {'budget': 100});

        expect(result, {'id': '7'});
        expect(seen.method, 'POST');
        expect(seen.headers['Content-Type'], contains('application/json'));
        expect(jsonDecode(seen.body), {'budget': 100});
      },
    );

    test('DELETE with 204 and an empty body completes', () async {
      final client = clientWith((_) async => http.Response('', 204));

      await expectLater(client.delete('/trips/7'), completes);
    });
  });

  group('ApiClient auth header', () {
    test('adds Bearer from secure storage', () async {
      late http.Request seen;
      final client = clientWith((request) async {
        seen = request;
        return json([]);
      }, store: InMemorySecureStore('abc123'));

      await client.get('/trips');

      expect(seen.headers['Authorization'], 'Bearer abc123');
    });

    test('sends no Authorization header without a token', () async {
      late http.Request seen;
      final client = clientWith((request) async {
        seen = request;
        return json([]);
      });

      await client.get('/trips');

      expect(seen.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('ApiClient errors', () {
    test('401 -> UnauthorizedException', () {
      final client = clientWith((_) async => http.Response('', 401));
      expect(client.get('/x'), throwsA(isA<UnauthorizedException>()));
    });

    test('404 -> NotFoundException', () {
      final client = clientWith((_) async => http.Response('', 404));
      expect(client.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('422 -> BadRequestException with the status', () {
      final client = clientWith((_) async => http.Response('', 422));
      expect(
        client.get('/x'),
        throwsA(
          isA<BadRequestException>().having((e) => e.status, 'status', 422),
        ),
      );
    });

    test('500 -> ServerException with the status', () {
      final client = clientWith((_) async => http.Response('', 500));
      expect(
        client.get('/x'),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('SocketException -> NoConnectionException', () {
      final client = clientWith(
        (_) async => throw const SocketException('no route to host'),
      );
      expect(client.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a server that never answers -> NoConnectionException', () {
      final client = clientWith(
        (_) => Completer<http.Response>().future,
        timeout: const Duration(milliseconds: 50),
      );
      expect(client.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('invalid JSON -> BadResponseException', () {
      final client = clientWith((_) async => http.Response('<html>', 200));
      expect(client.get('/x'), throwsA(isA<BadResponseException>()));
    });
  });
}
