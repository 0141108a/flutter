import 'country.dart';

abstract interface class CatalogueCache {
  Future<({List<Country> countries, DateTime savedAt})?> read();

  Future<void> write(List<Country> countries);
}
