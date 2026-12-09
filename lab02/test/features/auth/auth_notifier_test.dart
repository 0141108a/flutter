import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/core/storage/in_memory_secure_store.dart';
import 'package:lab02/features/auth/data/fake_auth_repository.dart';
import 'package:lab02/features/auth/state/auth_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('wrong credentials keep the user signed out with an error', () async {
    final notifier = AuthNotifier(FakeAuthRepository(InMemorySecureStore()));

    await notifier.signIn('demo', 'nope');

    expect(notifier.isSignedIn, isFalse);
    expect(notifier.error, isA<BadRequestException>());
  });

  test('right credentials sign in and store the token', () async {
    final store = InMemorySecureStore();
    final notifier = AuthNotifier(FakeAuthRepository(store));

    await notifier.signIn('demo', 'demo');

    expect(notifier.isSignedIn, isTrue);
    expect(await store.readToken(), isNotNull);
  });

  test('restore opens signed in when a token is stored', () async {
    final notifier = AuthNotifier(
      FakeAuthRepository(InMemorySecureStore('saved')),
    );

    await notifier.restore();

    expect(notifier.isSignedIn, isTrue);
  });

  test('sign out deletes the token', () async {
    final store = InMemorySecureStore('saved');
    final notifier = AuthNotifier(FakeAuthRepository(store));
    await notifier.restore();

    await notifier.signOut();

    expect(notifier.isSignedIn, isFalse);
    expect(await store.readToken(), isNull);
  });
}
