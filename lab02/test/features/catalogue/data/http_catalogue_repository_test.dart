import 'dart:convert';
import 'dart:io';

import 'package:lab02/core/api/api_client.dart';
import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/core/storage/in_memory_secure_store.dart';
import 'package:lab02/features/catalogue/data/country.dart';
import 'package:lab02/features/catalogue/data/country_name.dart';
import 'package:lab02/features/catalogue/data/http_catalogue_repository.dart';
import 'package:lab02/features/catalogue/data/memory_catalogue_cache.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// countries.dev record shape: plain-string name/capital, alpha3Code.
const _japan = {
  'alpha3Code': 'JPN',
  'name': 'Japan',
  'nativeName': 'Japan',
  'capital': 'Tokyo',
  'region': 'Asia',
  'population': 125000000,
  'flags': {'png': 'https://flagcdn.com/jp.png'},
};

HttpCatalogueRepository repoWith(
  MockClientHandler handler, {
  MemoryCatalogueCache? cache,
}) => HttpCatalogueRepository(
  ApiClient(
    MockClient(handler),
    host: 'restcountries.test',
    store: InMemorySecureStore(),
    authenticated: false,
  ),
  cache ?? MemoryCatalogueCache(),
);

void main() {
  test('an empty query uses the API region endpoint', () async {
    late Uri seen;
    final repo = repoWith((request) async {
      seen = request.url;
      return http.Response(jsonEncode([_japan]), 200);
    });

    final result = await repo.load(region: 'Asia');

    expect(seen.path, '/region/asia');
    expect(seen.queryParameters['fields'], isNotEmpty);
    expect(result.countries.single.name.common, 'Japan');
    expect(result.countries.single.name.official, 'Japan');
    expect(result.countries.single.capital, 'Tokyo');
    expect(result.fromCache, isFalse);
  });

  test('a query uses the API name endpoint', () async {
    late Uri seen;
    final repo = repoWith((request) async {
      seen = request.url;
      return http.Response(jsonEncode([_japan]), 200);
    });

    await repo.load(query: 'jap', region: 'Asia');

    expect(seen.path, '/name/jap');
  });

  test('404 means no match: an empty list, not an error', () async {
    final repo = repoWith((_) async => http.Response('', 404));

    final result = await repo.load(query: 'zzz', region: 'Asia');

    expect(result.countries, isEmpty);
  });

  test('offline with a cache returns it with the flag and its age', () async {
    final saved = DateTime(2026, 12, 1);
    final cache = MemoryCatalogueCache((
      countries: [
        const Country(
          code: 'KAZ',
          name: CountryName(
            common: 'Kazakhstan',
            official: 'Republic of Kazakhstan',
          ),
          region: 'Asia',
          population: 19000000,
        ),
      ],
      savedAt: saved,
    ));
    final repo = repoWith(
      (_) async => throw const SocketException('offline'),
      cache: cache,
    );

    final result = await repo.load(region: 'Asia');

    expect(result.fromCache, isTrue);
    expect(result.savedAt, saved);
    expect(result.countries.single.code, 'KAZ');
  });

  test('offline with no cache is NoConnectionException', () {
    final repo = repoWith((_) async => throw const SocketException('offline'));

    expect(repo.load(region: 'Asia'), throwsA(isA<NoConnectionException>()));
  });

  test('a good answer is written to the cache', () async {
    final cache = MemoryCatalogueCache();
    final repo = repoWith(
      (_) async => http.Response(jsonEncode([_japan]), 200),
      cache: cache,
    );

    await repo.load(region: 'Asia');

    expect((await cache.read())?.countries.single.code, 'JPN');
  });

  test('a wrong field type names the resource and the field', () async {
    final repo = repoWith(
      (_) async => http.Response(
        jsonEncode([
          {..._japan, 'alpha3Code': 42},
        ]),
        200,
      ),
    );

    await expectLater(
      repo.load(region: 'Asia'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.message,
          'message',
          contains('alpha3Code'),
        ),
      ),
    );
  });
}
