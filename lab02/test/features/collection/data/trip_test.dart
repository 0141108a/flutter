import 'package:lab02/features/collection/data/trip.dart';
import 'package:lab02/features/collection/data/trip_status.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> validJson() => {
  'id': '7',
  'countryCode': 'JPN',
  'countryName': 'Japan',
  'startDate': '2027-03-01T00:00:00.000',
  'endDate': '2027-03-11T00:00:00.000',
  'budget': 2500.5,
  'notes': 'cherry blossoms',
  'rating': 5,
};

void main() {
  test('fromJson parses a valid object', () {
    final trip = Trip.fromJson(validJson());

    expect(trip.id, '7');
    expect(trip.budget, 2500.5);
    expect(trip.startDate, DateTime(2027, 3, 1));
    expect(trip.rating, 5);
  });

  test('toJson round-trips', () {
    expect(Trip.fromJson(validJson()).toJson(), validJson());
  });

  test('budget given as int is converted to double', () {
    expect(Trip.fromJson(validJson()..['budget'] = 2000).budget, 2000.0);
  });

  test('notes and rating may be absent', () {
    final json = validJson()
      ..remove('notes')
      ..remove('rating');

    final trip = Trip.fromJson(json);

    expect(trip.notes, isNull);
    expect(trip.rating, isNull);
  });

  test('a wrong type for budget throws FormatException', () {
    final json = validJson()..['budget'] = 'cheap';

    expect(() => Trip.fromJson(json), throwsFormatException);
  });

  test('an unparsable date throws FormatException naming the field', () {
    final json = validJson()..['endDate'] = 'next summer';

    expect(
      () => Trip.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('endDate'),
        ),
      ),
    );
  });

  test('nights is derived from the dates', () {
    expect(Trip.fromJson(validJson()).nights, 10);
  });

  test('statusAt: planned before, ongoing during, past after', () {
    final trip = Trip.fromJson(validJson());

    expect(trip.statusAt(DateTime(2027, 2, 1)), TripStatus.planned);
    expect(trip.statusAt(DateTime(2027, 3, 5)), TripStatus.ongoing);
    expect(trip.statusAt(DateTime(2027, 4, 1)), TripStatus.past);
  });

  test('copyWith changes only the given field', () {
    final trip = Trip.fromJson(validJson()).copyWith(budget: 100);

    expect(trip.budget, 100);
    expect(trip.countryName, 'Japan');
  });
}
