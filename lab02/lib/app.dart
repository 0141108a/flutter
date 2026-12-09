import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/auth/state/auth_notifier.dart';
import 'features/auth/ui/login_screen.dart';
import 'features/catalogue/data/country.dart';
import 'features/catalogue/ui/catalogue_detail_screen.dart';
import 'features/collection/data/trip.dart';
import 'features/collection/ui/trip_form_screen.dart';
import 'features/settings/state/settings_notifier.dart';
import 'features/settings/ui/about_screen.dart';
import 'home_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<SettingsNotifier, ThemeMode>(
      (s) => s.themeMode,
    );
    return MaterialApp(
      title: 'Trip Planner',
      themeMode: themeMode,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const _Root(),
      onGenerateRoute: _route,
    );
  }

  Route<dynamic>? _route(RouteSettings settings) {
    switch (settings.name) {
      case Routes.catalogueDetail:
        final country = settings.arguments;
        if (country is! Country) {
          return null;
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CatalogueDetailScreen(country: country),
        );
      case Routes.tripForm:
        final initial = settings.arguments;
        return MaterialPageRoute<Trip>(
          settings: settings,
          builder: (_) =>
              TripFormScreen(initial: initial is Trip ? initial : null),
        );
      case Routes.about:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AboutScreen(),
        );
    }
    return null;
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final signedIn = context.select<AuthNotifier, bool>((a) => a.isSignedIn);
    return signedIn ? const HomeScreen() : const LoginScreen();
  }
}
