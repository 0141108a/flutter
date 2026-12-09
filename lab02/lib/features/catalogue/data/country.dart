import 'package:flutter/foundation.dart';

import 'country_name.dart';

@immutable
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.region,
    required this.population,
    this.capital,
    this.flagPng,
  });

  final String code;
  final CountryName name;
  final String region;
  final int population;
  final String? capital;
  final String? flagPng;

  factory Country.fromJson(Map<String, dynamic> json) {
    final code = json['cca3'];
    final name = json['name'];
    final region = json['region'];
    final population = json['population'];
    if (code is! String) {
      throw const FormatException('Country.cca3: expected String');
    }
    if (name is! Map<String, dynamic>) {
      throw const FormatException('Country.name: expected object');
    }
    if (region is! String) {
      throw const FormatException('Country.region: expected String');
    }
    if (population is! num) {
      throw const FormatException('Country.population: expected number');
    }

    String? capital;
    final capitals = json['capital'];
    if (capitals is List && capitals.isNotEmpty) {
      final first = capitals.first;
      if (first is String) {
        capital = first;
      }
    }

    String? flagPng;
    final flags = json['flags'];
    if (flags is Map<String, dynamic>) {
      final png = flags['png'];
      if (png is String) {
        flagPng = png;
      }
    }

    return Country(
      code: code,
      name: CountryName.fromJson(name),
      region: region,
      population: population.toInt(),
      capital: capital,
      flagPng: flagPng,
    );
  }

  Map<String, dynamic> toJson() => {
    'cca3': code,
    'name': name.toJson(),
    'capital': [if (capital != null) capital],
    'region': region,
    'population': population,
    'flags': {if (flagPng != null) 'png': flagPng},
  };

  Country copyWith({
    String? code,
    CountryName? name,
    String? region,
    int? population,
    String? capital,
    String? flagPng,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    region: region ?? this.region,
    population: population ?? this.population,
    capital: capital ?? this.capital,
    flagPng: flagPng ?? this.flagPng,
  );
}
