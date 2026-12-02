import 'package:flutter_test/flutter_test.dart';
import 'package:week13/core/api/api_exception.dart';
import 'package:week13/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  group('UsersModel', () {
    test('load gets users from repository', () async {
      final model = UsersModel(FakeUserRepository());

      await model.load();

      expect(model.items.length, 2);
      expect(model.items.first.name, 'Leanne Graham');
      expect(model.error, isNull);
      expect(model.loading, false);
    });

    test('load saves connection error and stops loading', () async {
      final model = UsersModel(FakeUserRepository(fail: true));

      await model.load();

      expect(model.items, isEmpty);
      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, false);
    });
  });
}
