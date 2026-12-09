import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._client, this._store);

  final ApiClient _client;
  final SecureStore _store;

  @override
  Future<bool> hasSession() async => (await _store.readToken()) != null;

  @override
  Future<void> signIn(String username, String password) async {
    try {
      final body = await _client.post(
        '/auth/login',
        {'username': username, 'password': password, 'expiresInMins': 60},
        expect: {200},
      );
      await _store.writeToken(_readToken(body));
    } on BadRequestException {
      throw const BadRequestException(400, 'Wrong username or password');
    }
  }

  @override
  Future<void> signOut() => _store.deleteToken();

  String _readToken(Object? body) {
    if (body is Map<String, dynamic>) {
      final token = body['accessToken'] ?? body['token'];
      if (token is String && token.isNotEmpty) {
        return token;
      }
    }
    throw const BadResponseException('Login: no token in the response');
  }
}
