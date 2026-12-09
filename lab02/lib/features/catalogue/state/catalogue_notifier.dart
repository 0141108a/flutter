import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/catalogue_repository.dart';
import '../data/country.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository);

  final CatalogueRepository _repository;

  List<Country> _items = const [];
  bool _loading = false;
  bool _fromCache = false;
  DateTime? _savedAt;
  ApiException? _error;
  String _query = '';
  String _region = 'Europe';
  int _requestId = 0;
  bool _disposed = false;

  List<Country> get items => _items;
  bool get isLoading => _loading;
  bool get fromCache => _fromCache;
  DateTime? get savedAt => _savedAt;
  ApiException? get error => _error;
  String get query => _query;
  String get region => _region;

  Future<void> load({String? query, required String region}) async {
    _region = region;
    if (query != null) {
      _query = query.trim();
      _items = const [];
    }
    final id = ++_requestId;
    _loading = true;
    _error = null;
    _notify();
    try {
      final result = await _repository.load(query: _query, region: region);
      if (_isStale(id)) {
        return;
      }
      _items = result.countries;
      _fromCache = result.fromCache;
      _savedAt = result.savedAt;
    } on ApiException catch (e) {
      if (_isStale(id)) {
        return;
      }
      _items = const [];
      _fromCache = false;
      _error = e;
    }
    _loading = false;
    _notify();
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
