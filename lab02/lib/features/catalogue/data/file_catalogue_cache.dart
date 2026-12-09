import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'catalogue_cache.dart';
import 'country.dart';

class FileCatalogueCache implements CatalogueCache {
  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/catalogue_cache.json');
  }

  @override
  Future<({List<Country> countries, DateTime savedAt})?> read() async {
    try {
      final file = await _file();
      if (!file.existsSync()) {
        return null;
      }
      final raw = jsonDecode(await file.readAsString());
      if (raw is! Map<String, dynamic>) {
        return null;
      }
      final savedAt = DateTime.tryParse('${raw['savedAt']}');
      final list = raw['countries'];
      if (savedAt == null || list is! List) {
        return null;
      }
      final countries = <Country>[];
      for (final item in list) {
        if (item is! Map<String, dynamic>) {
          return null;
        }
        countries.add(Country.fromJson(item));
      }
      return (countries: countries, savedAt: savedAt);
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(List<Country> countries) async {
    try {
      final file = await _file();
      await file.writeAsString(
        jsonEncode({
          'savedAt': DateTime.now().toIso8601String(),
          'countries': [for (final c in countries) c.toJson()],
        }),
      );
    } on FileSystemException catch (e) {
      log('cache write failed: ${e.message}', name: 'cache');
    }
  }
}
