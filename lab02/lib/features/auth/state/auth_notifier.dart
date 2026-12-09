import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  AuthNotifier(this._repository);

  final AuthRepository _repository;

  bool _signedIn = false;
  bool _busy = false;
  bool _disposed = false;
  ApiException? _error;

  bool get isSignedIn => _signedIn;
  bool get isBusy => _busy;
  ApiException? get error => _error;

  Future<void> restore() async {
    _signedIn = await _repository.hasSession();
    _notify();
  }

  Future<void> signIn(String username, String password) async {
    if (_busy) {
      return;
    }
    _busy = true;
    _error = null;
    _notify();
    try {
      await _repository.signIn(username, password);
      _signedIn = true;
    } on ApiException catch (e) {
      _error = e;
    }
    _busy = false;
    _notify();
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _signedIn = false;
    _error = null;
    _notify();
  }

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
