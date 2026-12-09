import '../../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    List<Trip>? seed,
    this.failWith,
    this.delay = Duration.zero,
  }) : _trips = List.of(seed ?? _defaultSeed);

  ApiException? failWith;
  Duration delay;
  final List<Trip> _trips;
  int _nextId = 4;

  Future<void> _gate() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final error = failWith;
    if (error != null) {
      throw error;
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    await _gate();
    return List.of(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    await _gate();
    return _trips.firstWhere(
      (t) => t.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<Trip> create(Trip trip) async {
    await _gate();
    final saved = trip.copyWith(id: 'fake-${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _gate();
    final index = _trips.indexWhere((t) => t.id == trip.id);
    if (index < 0) {
      throw const NotFoundException();
    }
    _trips[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _gate();
    final before = _trips.length;
    _trips.removeWhere((t) => t.id == id);
    if (_trips.length == before) {
      throw const NotFoundException();
    }
  }

  static final List<Trip> _defaultSeed = [
    Trip(
      id: 'fake-1',
      countryCode: 'JPN',
      countryName: 'Japan',
      startDate: DateTime(2027, 3, 1),
      endDate: DateTime(2027, 3, 11),
      budget: 2500,
      notes: 'Cherry blossoms',
    ),
    Trip(
      id: 'fake-2',
      countryCode: 'FRA',
      countryName: 'France',
      startDate: DateTime(2025, 6, 1),
      endDate: DateTime(2025, 6, 8),
      budget: 1800,
      rating: 4,
    ),
    Trip(
      id: 'fake-3',
      countryCode: 'KAZ',
      countryName: 'Kazakhstan',
      startDate: DateTime(2027, 12, 20),
      endDate: DateTime(2027, 12, 27),
      budget: 600,
    ),
  ];
}
