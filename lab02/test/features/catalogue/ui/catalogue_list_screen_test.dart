import 'package:flutter/material.dart';
import 'package:lab02/core/api/api_exception.dart';
import 'package:lab02/features/catalogue/data/fake_catalogue_repository.dart';
import 'package:lab02/features/catalogue/state/catalogue_notifier.dart';
import 'package:lab02/features/catalogue/ui/catalogue_list_screen.dart';
import 'package:lab02/features/settings/state/settings_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('503 shows the status and Retry loads the list', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = FakeCatalogueRepository(failWith: const ServerException(503));

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsNotifier(prefs)),
          ChangeNotifierProvider(
            create: (_) => CatalogueNotifier(repo)..load(region: 'Asia'),
          ),
        ],
        child: const MaterialApp(home: CatalogueListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsOneWidget);

    repo.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Kazakhstan'), findsOneWidget);
  });
}
