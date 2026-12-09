import 'package:flutter/foundation.dart';

import 'country.dart';

@immutable
class CatalogueResult {
  const CatalogueResult(this.countries, {this.fromCache = false, this.savedAt});

  final List<Country> countries;

  final bool fromCache;

  final DateTime? savedAt;
}
