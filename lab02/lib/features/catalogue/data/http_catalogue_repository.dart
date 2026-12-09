import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'catalogue_cache.dart';
import 'catalogue_repository.dart';
import 'catalogue_result.dart';
import 'country.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._client, this._cache);

  static const _fields = 'name,cca3,capital,region,population,flags';

  final ApiClient _client;
  final CatalogueCache _cache;

  @override
  Future<CatalogueResult> load({
    String query = '',
    required String region,
  }) async {
    final text = query.trim().replaceAll('/', ' ');
    final path = text.isEmpty
        ? '/v3.1/region/${region.toLowerCase()}'
        : '/v3.1/name/$text';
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
        countries.add(Country.fromJson(item));
      }
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
    countries.sort((a, b) => a.name.common.compareTo(b.name.common));
    return countries;
  }
}
