import 'catalogue_cache.dart';
import 'country.dart';

class MemoryCatalogueCache implements CatalogueCache {
  MemoryCatalogueCache([this._saved]);

  ({List<Country> countries, DateTime savedAt})? _saved;

  @override
  Future<({List<Country> countries, DateTime savedAt})?> read() async => _saved;

  @override
  Future<void> write(List<Country> countries) async {
    _saved = (countries: List.of(countries), savedAt: DateTime.now());
  }
}
