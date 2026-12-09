import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/catalogue/ui/catalogue_list_screen.dart';
import 'features/collection/state/collection_notifier.dart';
import 'features/collection/ui/collection_screen.dart';
import 'features/settings/ui/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          CatalogueListScreen(),
          CollectionScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.public), label: 'Countries'),
          NavigationDestination(icon: _TripsIcon(), label: 'My trips'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }
}

class _TripsIcon extends StatelessWidget {
  const _TripsIcon();

  @override
  Widget build(BuildContext context) {
    final count = context.select<CollectionNotifier, int>((n) => n.count);
    return Badge(
      label: Text('$count'),
      isLabelVisible: count > 0,
      child: const Icon(Icons.luggage),
    );
  }
}
