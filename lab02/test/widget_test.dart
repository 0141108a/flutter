import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab02/app.dart';
import 'package:lab02/core/storage/in_memory_secure_store.dart';
import 'package:lab02/features/auth/data/fake_auth_repository.dart';
import 'package:lab02/features/auth/state/auth_notifier.dart';
import 'package:lab02/features/catalogue/data/fake_catalogue_repository.dart';
import 'package:lab02/features/catalogue/state/catalogue_notifier.dart';
import 'package:lab02/features/collection/data/fake_trip_repository.dart';
import 'package:lab02/features/collection/state/collection_notifier.dart';
import 'package:lab02/features/settings/data/photo_service.dart';
import 'package:lab02/features/settings/state/settings_notifier.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('signed out shows login, demo sign-in opens the catalogue', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsNotifier(prefs);
    final auth = AuthNotifier(FakeAuthRepository(InMemorySecureStore()));
    await auth.restore();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: auth),
          Provider(create: (_) => PhotoService()),
          ChangeNotifierProvider(
            create: (_) =>
                CatalogueNotifier(FakeCatalogueRepository())
                  ..load(region: settings.defaultRegion),
          ),
          ChangeNotifierProvider(
            create: (_) => CollectionNotifier(FakeTripRepository())..load(),
          ),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Trip Planner'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'demo');
    await tester.enterText(find.byType(TextFormField).last, 'demo');
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    // Default region is Europe, so the fake catalogue shows France first.
    // "Countries" appears twice: the AppBar title and the nav destination.
    expect(find.text('Countries'), findsWidgets);
    expect(find.text('France'), findsOneWidget);
  });
}
