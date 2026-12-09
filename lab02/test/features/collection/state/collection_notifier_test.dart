import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/features/collection/data/fake_trip_repository.dart';
import 'package:lab02/features/collection/data/trip.dart';
import 'package:lab02/features/collection/state/collection_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

Trip newTrip() => Trip(
  countryCode: 'CAN',
  countryName: 'Canada',
  startDate: DateTime(2027, 7, 1),
  endDate: DateTime(2027, 7, 5),
  budget: 900,
);

void main() {
  test('data: load fills items and count', () async {
    final notifier = CollectionNotifier(FakeTripRepository());

    await notifier.load();

    expect(notifier.count, 3);
    expect(notifier.error, isNull);
  });

  test('NoConnection: load reports it', () async {
    final notifier = CollectionNotifier(
      FakeTripRepository(failWith: const NoConnectionException()),
    );

    await notifier.load();

    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.items, isEmpty);
  });

  test('save creates a trip and the list shows the server answer', () async {
    final notifier = CollectionNotifier(FakeTripRepository());
    await notifier.load();

    final result = await notifier.save(newTrip());

    expect(result.error, isNull);
    expect(result.saved?.id, isNotNull);
    expect(notifier.count, 4);
  });

  test('save of a trip with an id updates it', () async {
    final notifier = CollectionNotifier(FakeTripRepository());
    await notifier.load();
    final first = notifier.items.first;

    await notifier.save(first.copyWith(budget: 1));

    expect(notifier.items.firstWhere((t) => t.id == first.id).budget, 1);
    expect(notifier.count, 3);
  });

  test('remove deletes on the server and reloads', () async {
    final notifier = CollectionNotifier(FakeTripRepository());
    await notifier.load();

    final error = await notifier.remove(notifier.items.first);

    expect(error, isNull);
    expect(notifier.count, 2);
  });

  test('a failed delete returns the error and keeps the list', () async {
    final repo = FakeTripRepository();
    final notifier = CollectionNotifier(repo);
    await notifier.load();
    repo.failWith = const ServerException(500);

    final error = await notifier.remove(notifier.items.first);

    expect(error, isA<ServerException>());
    expect(notifier.count, 3);
    expect(notifier.isBusy, isFalse);
  });
}
