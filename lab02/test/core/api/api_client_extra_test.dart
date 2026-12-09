import 'dart:convert';

import 'package:lab02/core/api/api_client.dart';
import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/core/storage/in_memory_secure_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('an unexpected success status becomes BadResponseException', () {
    final client = ApiClient(
      MockClient((_) async => http.Response(jsonEncode({'id': '1'}), 200)),
      host: 'api.test',
      store: InMemorySecureStore(),
    );

    expect(
      client.post('/trips', {'a': 1}, expect: {201}),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('authenticated: false never sends the token', () async {
    late http.Request seen;
    final client = ApiClient(
      MockClient((request) async {
        seen = request;
        return http.Response('[]', 200);
      }),
      host: 'restcountries.test',
      store: InMemorySecureStore('secret'),
      authenticated: false,
    );

    await client.get('/v3.1/all');

    expect(seen.headers.containsKey('Authorization'), isFalse);
  });
}
