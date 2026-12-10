import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/flutter_secure_store.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/fake_auth_repository.dart';
import 'features/auth/data/http_auth_repository.dart';
import 'features/auth/state/auth_notifier.dart';
import 'features/catalogue/data/catalogue_repository.dart';
import 'features/catalogue/data/fake_catalogue_repository.dart';
import 'features/catalogue/data/file_catalogue_cache.dart';
import 'features/catalogue/data/http_catalogue_repository.dart';
import 'features/catalogue/state/catalogue_notifier.dart';
import 'features/collection/data/fake_trip_repository.dart';
import 'features/collection/data/http_trip_repository.dart';
import 'features/collection/data/trip_repository.dart';
import 'features/collection/state/collection_notifier.dart';
import 'features/settings/data/photo_service.dart';
import 'features/settings/state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final store = FlutterSecureStore();

  final AuthRepository authRepository;
  final CatalogueRepository catalogueRepository;
  final TripRepository tripRepository;
  if (Env.useFakes) {
    authRepository = FakeAuthRepository(store);
    catalogueRepository = FakeCatalogueRepository();
    tripRepository = FakeTripRepository();
  } else {
    final collectionClient = ApiClient.live(
      host: Env.collectionHost,
      store: store,
      scheme: Env.collectionScheme,
      port: Env.collectionPort > 0 ? Env.collectionPort : null,
    );
    final catalogueClient = ApiClient.live(
      host: Env.catalogueHost,
      store: store,
      authenticated: false,
    );
    final loginClient = ApiClient.live(
      host: Env.authHost,
      store: store,
      authenticated: false,
    );
    authRepository = HttpAuthRepository(loginClient, store);
    catalogueRepository = HttpCatalogueRepository(
      catalogueClient,
      FileCatalogueCache(),
    );
    tripRepository = HttpTripRepository(
      collectionClient,
      basePath: Env.collectionBasePath,
    );
  }

  final settings = SettingsNotifier(prefs);
  final auth = AuthNotifier(authRepository);
  await auth.restore();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: auth),
        Provider(create: (_) => PhotoService()),
        ChangeNotifierProvider(
          create: (_) =>
              CatalogueNotifier(catalogueRepository)
                ..load(region: settings.defaultRegion),
        ),
        ChangeNotifierProvider(
          create: (_) => CollectionNotifier(tripRepository)..load(),
        ),
      ],
      child: const App(),
    ),
  );
}
