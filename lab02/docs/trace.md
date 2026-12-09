# Planted crash, annotated (R38)

Deliberately planted crash (temporary scratch test, removed after capture):

```dart
Country.fromJson(const {
  'cca3': 'KAZ',
  'name': {'common': 'Kazakhstan', 'official': 'Republic of Kazakhstan'},
  'region': 'Asia',
  'population': 'many', // wrong type on purpose
});
```

Captured output (`flutter test test/scratch_trace_test.dart`, 2026-12-09):

```
FormatException: Country.population: expected number
package:lab02/features/catalogue/data/country.dart 38:7  new Country.fromJson
test\scratch_trace_test.dart 6:13                        main.<fn>
```

Annotation:

- **Message**: `FormatException: Country.population: expected number` — the
  offending field is named in the message.
- **First own frame**: `lib/features/catalogue/data/country.dart:38:7`
  (the `throw` inside `Country.fromJson` when `population` is not a `num`).
- **Path to the cause**: caller → `Country.fromJson` type check →
  `FormatException`. In the real app the same throw is caught in
  `HttpCatalogueRepository._parse`, which wraps it as
  `BadResponseException('Country.population: expected number')` (R15), and
  the screen shows that message with a Retry button. The regression test
  `country_test.dart` ("a wrong type throws FormatException naming the
  field") keeps this red if the check is removed.
