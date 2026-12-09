import 'dart:convert';

import 'package:lab02/core/api/api_client.dart';
import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/core/storage/in_memory_secure_store.dart';
import 'package:lab02/features/collection/data/http_trip_repository.dart';
import 'package:lab02/features/collection/data/trip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> tripJson({Object? budget = 1000}) => {
  'id': '1',
  'countryCode': 'JPN',
  'countryName': 'Japan',
  'startDate': '2027-03-01T00:00:00.000',
  'endDate': '2027-03-11T00:00:00.000',
  'budget': budget,
  'notes': null,
  'rating': null,
};

HttpTripRepository repoWith(MockClientHandler handler) => HttpTripRepository(
  ApiClient(
    MockClient(handler),
    host: 'api.test',
    store: InMemorySecureStore(),
  ),
);

void main() {
  test('getAll parses the array', () async {
    final repo = repoWith(
      (_) async => http.Response(jsonEncode([tripJson()]), 200),
    );

    final trips = await repo.getAll();

    expect(trips.single.countryName, 'Japan');
  });

  test('create POSTs to /api/v1/trips and accepts 201', () async {
    late http.Request seen;
    final repo = repoWith((request) async {
      seen = request;
      return http.Response(jsonEncode(tripJson()), 201);
    });

    final saved = await repo.create(
      Trip(
        countryCode: 'JPN',
        countryName: 'Japan',
        startDate: DateTime(2027, 3, 1),
        endDate: DateTime(2027, 3, 11),
        budget: 1000,
      ),
    );

    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/v1/trips');
    expect(saved.id, '1');
  });

  test('create answered with 200 is a BadResponseException', () {
    final repo = repoWith(
      (_) async => http.Response(jsonEncode(tripJson()), 200),
    );

    expect(
      repo.create(Trip.fromJson(tripJson())),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('delete accepts 200 and 204', () async {
    final ok = repoWith((_) async => http.Response('{}', 200));
    final noContent = repoWith((_) async => http.Response('', 204));

    await expectLater(ok.delete('1'), completes);
    await expectLater(noContent.delete('1'), completes);
  });

  test('a missing trip is NotFoundException', () {
    final repo = repoWith((_) async => http.Response('', 404));

    expect(repo.getById('9'), throwsA(isA<NotFoundException>()));
  });

  test('a wrong field type names the resource and the field', () {
    final repo = repoWith(
      (_) async => http.Response(jsonEncode([tripJson(budget: 'lots')]), 200),
    );

    expect(
      repo.getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('Trip.budget'),
        ),
      ),
    );
  });
}
