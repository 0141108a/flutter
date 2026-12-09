import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._store, {this.failWith});

  final SecureStore _store;
  ApiException? failWith;

  @override
  Future<bool> hasSession() async => (await _store.readToken()) != null;

  @override
  Future<void> signIn(String username, String password) async {
    final error = failWith;
    if (error != null) {
      throw error;
    }
    if (username != 'demo' || password != 'demo') {
      throw const BadRequestException(400, 'Wrong username or password');
    }
    await _store.writeToken('fake-token');
  }

  @override
  Future<void> signOut() => _store.deleteToken();
}
