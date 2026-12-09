abstract interface class AuthRepository {
  Future<bool> hasSession();

  Future<void> signIn(String username, String password);

  Future<void> signOut();
}
