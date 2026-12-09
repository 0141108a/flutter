import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'catalogue_cache.dart';
import 'catalogue_repository.dart';
import 'catalogue_result.dart';
import 'country.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._client, this._cache);

  // countries.dev is the keyless REST Countries-compatible API used since
  // restcountries.com v3.1 was deprecated (it now returns an error payload
  // and v5 needs an API key). Its record shape (plain-string name/capital,
  // alpha3Code) is mapped onto the v3.1 shape Country.fromJson expects.
  static const _fields =
      'name,alpha3Code,nativeName,capital,region,population,flags';

  final ApiClient _client;
  final CatalogueCache _cache;

  @override
  Future<CatalogueResult> load({
    String query = '',
    required String region,
  }) async {
    final text = query.trim().replaceAll('/', ' ');
    final path = text.isEmpty
        ? '/region/${region.toLowerCase()}'
        : '/name/$text';
    try {
      final body = await _client.get(path, query: {'fields': _fields});
      final countries = _parse(body);
      await _cache.write(countries);
      return CatalogueResult(countries);
    } on NotFoundException {
      return const CatalogueResult([]);
    } on NoConnectionException {
      final cached = await _cache.read();
      if (cached == null) {
        rethrow;
      }
      return CatalogueResult(
        cached.countries,
        fromCache: true,
        savedAt: cached.savedAt,
      );
    }
  }

  List<Country> _parse(Object? body) {
    if (body is! List) {
      throw const BadResponseException('Countries: expected a JSON array');
    }
    final countries = <Country>[];
    try {
      for (final item in body) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException('Country: expected an object');
        }
        countries.add(_mapCountry(item));
      }
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
    countries.sort((a, b) => a.name.common.compareTo(b.name.common));
    return countries;
  }

  Country _mapCountry(Map<String, dynamic> item) {
    final code = item['alpha3Code'];
    if (code is! String) {
      throw const FormatException('Country.alpha3Code: expected String');
    }
    final name = item['name'];
    if (name is! String) {
      throw const FormatException('Country.name: expected String');
    }
    final nativeName = item['nativeName'];
    final capital = item['capital'];
    return Country.fromJson({
      'cca3': code,
      'name': {
        'common': name,
        'official': nativeName is String ? nativeName : name,
      },
      'capital': [if (capital is String && capital.isNotEmpty) capital],
      'region': item['region'],
      'population': item['population'],
      'flags': item['flags'],
    });
  }
}
