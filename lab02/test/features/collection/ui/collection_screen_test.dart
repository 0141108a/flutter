import 'package:flutter/material.dart';
import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/features/collection/data/fake_trip_repository.dart';
import 'package:lab02/features/collection/state/collection_notifier.dart';
import 'package:lab02/features/collection/ui/collection_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('offline shows the error and Retry loads the trips', (
    tester,
  ) async {
    final repo = FakeTripRepository(failWith: const NoConnectionException());

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CollectionNotifier(repo)..load(),
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('No connection'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);
  });

  testWidgets('an empty collection offers an action', (tester) async {
    final repo = FakeTripRepository(seed: const []);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => CollectionNotifier(repo)..load(),
        child: const MaterialApp(home: CollectionScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Add a trip'), findsWidgets);
  });
}
