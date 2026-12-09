import 'dart:async';

import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/features/catalogue/data/catalogue_repository.dart';
import 'package:lab02/features/catalogue/data/catalogue_result.dart';
import 'package:lab02/features/catalogue/data/fake_catalogue_repository.dart';
import 'package:lab02/features/catalogue/state/catalogue_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

class _SlowRepository implements CatalogueRepository {
  final completer = Completer<CatalogueResult>();

  @override
  Future<CatalogueResult> load({String query = '', required String region}) =>
      completer.future;
}

void main() {
  test('data: the region list is loaded', () async {
    final notifier = CatalogueNotifier(FakeCatalogueRepository());

    await notifier.load(region: 'Asia');

    expect(notifier.items.map((c) => c.name.common), ['Japan', 'Kazakhstan']);
    expect(notifier.error, isNull);
    expect(notifier.isLoading, isFalse);
  });

  test('NoConnection: the error is kept and the list is empty', () async {
    final notifier = CatalogueNotifier(
      FakeCatalogueRepository(failWith: const NoConnectionException()),
    );

    await notifier.load(region: 'Asia');

    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.items, isEmpty);
  });

  test('a search goes to the repository and replaces the list', () async {
    final notifier = CatalogueNotifier(FakeCatalogueRepository());

    await notifier.load(query: 'fra', region: 'Asia');

    expect(notifier.items.single.name.common, 'France');
    expect(notifier.query, 'fra');
  });

  test('retry after an error recovers', () async {
    final repo = FakeCatalogueRepository(failWith: const ServerException(503));
    final notifier = CatalogueNotifier(repo);
    await notifier.load(region: 'Asia');

    repo.failWith = null;
    await notifier.load(region: 'Asia');

    expect(notifier.error, isNull);
    expect(notifier.items, isNotEmpty);
  });

  test('leaving the screen mid-flight: no notify after dispose', () async {
    final repo = _SlowRepository();
    final notifier = CatalogueNotifier(repo);
    final loading = notifier.load(region: 'Asia');

    notifier.dispose();
    repo.completer.complete(const CatalogueResult([]));

    await expectLater(loading, completes);
  });
}
