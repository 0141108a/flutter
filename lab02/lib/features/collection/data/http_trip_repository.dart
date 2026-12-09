import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._client, {String basePath = '/api/v1'})
    : _collection = '$basePath/trips';

  final ApiClient _client;
  final String _collection;

  @override
  Future<List<Trip>> getAll() async {
    final body = await _client.get(_collection);
    if (body is! List) {
      throw const BadResponseException('Trips: expected a JSON array');
    }
    return [for (final item in body) _parse(item)];
  }

  @override
  Future<Trip> getById(String id) async =>
      _parse(await _client.get('$_collection/$id'));

  @override
  Future<Trip> create(Trip trip) async =>
      _parse(await _client.post(_collection, trip.toJson(), expect: {201}));

  @override
  Future<Trip> update(Trip trip) async {
    final id = trip.id;
    if (id == null) {
      throw ArgumentError.value(trip, 'trip', 'update needs a trip with an id');
    }
    return _parse(
      await _client.put('$_collection/$id', trip.toJson(), expect: {200}),
    );
  }

  @override
  Future<void> delete(String id) =>
      _client.delete('$_collection/$id', expect: {200, 204});

  Trip _parse(Object? item) {
    if (item is! Map<String, dynamic>) {
      throw const BadResponseException('Trip: expected a JSON object');
    }
    try {
      return Trip.fromJson(item);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }
}
