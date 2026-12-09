import 'package:flutter/foundation.dart';

@immutable
class CountryName {
  const CountryName({required this.common, required this.official});

  final String common;
  final String official;

  factory CountryName.fromJson(Map<String, dynamic> json) {
    final common = json['common'];
    final official = json['official'];
    if (common is! String) {
      throw const FormatException('CountryName.common: expected String');
    }
    if (official is! String) {
      throw const FormatException('CountryName.official: expected String');
    }
    return CountryName(common: common, official: official);
  }

  Map<String, dynamic> toJson() => {'common': common, 'official': official};

  CountryName copyWith({String? common, String? official}) => CountryName(
    common: common ?? this.common,
    official: official ?? this.official,
  );
}
