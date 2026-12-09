import '../../../core/api/api_exception.dart';
import 'catalogue_repository.dart';
import 'catalogue_result.dart';
import 'country.dart';
import 'country_name.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({
    this.failWith,
    this.delay = Duration.zero,
    List<Country>? seed,
  }) : _countries = seed ?? _defaultSeed;

  ApiException? failWith;
  Duration delay;
  final List<Country> _countries;

  @override
  Future<CatalogueResult> load({
    String query = '',
    required String region,
  }) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final error = failWith;
    if (error != null) {
      throw error;
    }

    final text = query.trim().toLowerCase();
    final found = _countries.where((c) {
      if (text.isEmpty) {
        return c.region.toLowerCase() == region.toLowerCase();
      }
      return c.name.common.toLowerCase().contains(text);
    }).toList()..sort((a, b) => a.name.common.compareTo(b.name.common));
    return CatalogueResult(found);
  }

  static Country _c(
    String code,
    String common,
    String official,
    String capital,
    String region,
    int population,
  ) => Country(
    code: code,
    name: CountryName(common: common, official: official),
    capital: capital,
    region: region,
    population: population,
  );

  static final List<Country> _defaultSeed = [
    _c(
      'KAZ',
      'Kazakhstan',
      'Republic of Kazakhstan',
      'Astana',
      'Asia',
      19000000,
    ),
    _c('JPN', 'Japan', 'Japan', 'Tokyo', 'Asia', 125000000),
    _c('FRA', 'France', 'French Republic', 'Paris', 'Europe', 68000000),
    _c(
      'DEU',
      'Germany',
      'Federal Republic of Germany',
      'Berlin',
      'Europe',
      83000000,
    ),
    _c('KEN', 'Kenya', 'Republic of Kenya', 'Nairobi', 'Africa', 54000000),
    _c(
      'BRA',
      'Brazil',
      'Federative Republic of Brazil',
      'Brasilia',
      'Americas',
      214000000,
    ),
    _c('CAN', 'Canada', 'Canada', 'Ottawa', 'Americas', 38000000),
    _c('NZL', 'New Zealand', 'New Zealand', 'Wellington', 'Oceania', 5000000),
  ];
}
