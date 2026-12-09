import 'package:lab02/features/catalogue/data/country.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> validJson() => {
  'cca3': 'KAZ',
  'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
  'capital': ['Astana'],
  'region': 'Asia',
  'population': 19000000,
  'flags': {'png': 'https://flagcdn.com/w320/kz.png'},
};

void main() {
  test('fromJson parses a valid object including the nested name', () {
    final country = Country.fromJson(validJson());

    expect(country.code, 'KAZ');
    expect(country.name.common, 'Kazakhstan');
    expect(country.capital, 'Astana');
    expect(country.population, 19000000);
  });

  test('toJson round-trips', () {
    expect(Country.fromJson(validJson()).toJson(), validJson());
  });

  test('population given as a double is converted to int', () {
    final country = Country.fromJson(validJson()..['population'] = 1.9e7);
    expect(country.population, 19000000);
  });

  test('missing or empty capital and flags are null, not a crash', () {
    final json = validJson()
      ..['capital'] = []
      ..remove('flags');

    final country = Country.fromJson(json);

    expect(country.capital, isNull);
    expect(country.flagPng, isNull);
  });

  test('a wrong type throws FormatException naming the field', () {
    final json = validJson()..['population'] = 'many';

    expect(
      () => Country.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('population'),
        ),
      ),
    );
  });

  test('a wrong type in the nested name throws', () {
    final json = validJson()..['name'] = {'common': 1, 'official': 'x'};

    expect(() => Country.fromJson(json), throwsFormatException);
  });
}
