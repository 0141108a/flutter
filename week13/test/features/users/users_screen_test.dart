import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:week13/features/settings/settings_model.dart';
import 'package:week13/features/users/users_model.dart';
import 'package:week13/features/users/users_screen.dart';

import '../../fakes/fake_shared_preferences_platform.dart';
import '../../fakes/fake_user_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows empty view when there are no users', (tester) async {
    SharedPreferencesAsyncPlatform.instance = FakeSharedPreferencesPlatform();

    final prefs = SharedPreferencesAsync();
    final usersModel = UsersModel(FakeUserRepository());
    final settingsModel = SettingsModel(prefs, dark: false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<UsersModel>.value(value: usersModel),
          ChangeNotifierProvider<SettingsModel>.value(value: settingsModel),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('No users'), findsOneWidget);
  });
}
