import 'package:flutter_test/flutter_test.dart';
import 'package:week13/features/users/user.dart';

import '../../fakes/user_json.dart';

void main() {
  group('User.fromJson', () {
    test('parses valid JSON correctly', () {
      final user = User.fromJson(userJson());

      expect(user.id, 1);
      expect(user.name, 'Leanne Graham');
      expect(user.email, 'Sincere@april.biz');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159);
    });

    test('throws TypeError when id is a String', () {
      final json = userJson();
      json['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
