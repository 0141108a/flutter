import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:week13/core/api/api_client.dart';
import 'package:week13/core/api/api_exception.dart';
import 'package:week13/features/users/user_repository.dart';
import 'package:week13/features/users/users_cache.dart';

import '../../fakes/fake_secure_store.dart';
import '../../fakes/user_json.dart';

void main() {
  group('HttpUserRepository', () {
    test('getById throws NotFoundException on 404', () async {
      final client = MockClient((request) async => http.Response('', 404));

      final repository = HttpUserRepository(
        ApiClient(client, FakeSecureStore()),
        UsersCache(),
      );

      await expectLater(
        repository.getById(99),
        throwsA(isA<NotFoundException>()),
      );

      client.close();
    });

    test('getById throws ServerException on 500', () async {
      final client = MockClient((request) async => http.Response('', 500));

      final repository = HttpUserRepository(
        ApiClient(client, FakeSecureStore()),
        UsersCache(),
      );

      await expectLater(repository.getById(1), throwsA(isA<ServerException>()));

      client.close();
    });

    test('getById throws NoConnectionException without connection', () async {
      final client = MockClient(
        (request) async => throw const SocketException('No internet'),
      );

      final repository = HttpUserRepository(
        ApiClient(client, FakeSecureStore()),
        UsersCache(),
      );

      await expectLater(
        repository.getById(1),
        throwsA(isA<NoConnectionException>()),
      );

      client.close();
    });

    test('getById throws BadResponseException for invalid JSON data', () async {
      final json = userJson(lat: -37.3159);

      final client = MockClient(
        (request) async => http.Response(
          jsonEncode(json),
          200,
          headers: {'content-type': 'application/json'},
        ),
      );

      final repository = HttpUserRepository(
        ApiClient(client, FakeSecureStore()),
        UsersCache(),
      );

      await expectLater(
        repository.getById(1),
        throwsA(isA<BadResponseException>()),
      );

      client.close();
    });
  });
}
