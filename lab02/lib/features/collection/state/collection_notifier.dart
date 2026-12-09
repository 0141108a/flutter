import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/trip.dart';
import '../data/trip_repository.dart';

typedef SaveResult = ({Trip? saved, ApiException? error});

class CollectionNotifier extends ChangeNotifier {
  CollectionNotifier(this._repository);

  final TripRepository _repository;

  List<Trip> _items = const [];
  bool _loading = false;
  bool _busy = false;
  ApiException? _error;
  int _requestId = 0;
  bool _disposed = false;

  List<Trip> get items => _items;
  int get count => _items.length;
  bool get isLoading => _loading;

  bool get isBusy => _busy;
  ApiException? get error => _error;

  Future<void> load({bool quiet = false}) async {
    final id = ++_requestId;
    if (!quiet) {
      _loading = true;
    }
    _error = null;
    _notify();
    try {
      final trips = await _repository.getAll();
      if (_isStale(id)) {
        return;
      }
      _items = trips;
    } on ApiException catch (e) {
      if (_isStale(id)) {
        return;
      }
      _items = const [];
      _error = e;
    }
    _loading = false;
    _notify();
  }

  Future<SaveResult> save(Trip trip) async {
    _busy = true;
    _notify();
    try {
      final saved = trip.id == null
          ? await _repository.create(trip)
          : await _repository.update(trip);
      await load(quiet: true);
      return (saved: saved, error: null);
    } on ApiException catch (e) {
      return (saved: null, error: e);
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<ApiException?> remove(Trip trip) async {
    final id = trip.id;
    if (id == null) {
      return null;
    }
    _busy = true;
    _notify();
    try {
      await _repository.delete(id);
      await load(quiet: true);
      return null;
    } on ApiException catch (e) {
      return e;
    } finally {
      _busy = false;
      _notify();
    }
  }

  bool _isStale(int id) => _disposed || id != _requestId;

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
