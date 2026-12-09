import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../../core/ui/date_label.dart';
import '../../../core/ui/empty_view.dart';
import '../../../core/ui/error_view.dart';
import '../../../core/ui/loading_view.dart';
import '../../settings/state/settings_notifier.dart';
import '../data/country.dart';
import '../state/catalogue_notifier.dart';
import 'country_flag.dart';

class CatalogueListScreen extends StatefulWidget {
  const CatalogueListScreen({super.key});

  @override
  State<CatalogueListScreen> createState() => _CatalogueListScreenState();
}

class _CatalogueListScreenState extends State<CatalogueListScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String text) {
    context.read<CatalogueNotifier>().load(
      query: text,
      region: context.read<SettingsNotifier>().defaultRegion,
    );
  }

  void _clear() {
    _controller.clear();
    _search('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Countries')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: _search,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: InputDecoration(
                hintText: 'Search countries',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: _clear,
                ),
              ),
            ),
          ),
          Expanded(child: _CatalogueBody(onClear: _clear)),
        ],
      ),
    );
  }
}

class _CatalogueBody extends StatelessWidget {
  const _CatalogueBody({required this.onClear});

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CatalogueNotifier>();
    // Retry/refresh repeats the last request (same region), not whatever
    // the settings default happens to be now.
    Future<void> reload() => context.read<CatalogueNotifier>().load(
      region: context.read<CatalogueNotifier>().region,
    );

    final error = notifier.error;
    if (notifier.isLoading && notifier.items.isEmpty) {
      return const LoadingView();
    }
    if (error != null) {
      return ErrorView(error: error, onRetry: reload);
    }
    if (notifier.items.isEmpty) {
      return EmptyView(
        message: notifier.query.isEmpty
            ? 'No countries in this region.'
            : 'No country matches "${notifier.query}".',
        actionLabel: 'Show the default list',
        onAction: onClear,
      );
    }
    return Column(
      children: [
        if (notifier.fromCache) _StaleBanner(savedAt: notifier.savedAt),
        Expanded(
          child: RefreshIndicator(
            onRefresh: reload,
            child: _CountryList(items: notifier.items),
          ),
        ),
      ],
    );
  }
}

class _StaleBanner extends StatelessWidget {
  const _StaleBanner({required this.savedAt});

  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final saved = savedAt;
    final age = saved == null
        ? ''
        : ' (saved ${DateTime.now().difference(saved).ago})';
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.tertiaryContainer,
      padding: const EdgeInsets.all(8),
      child: Text('Offline: showing the saved list$age'),
    );
  }
}

class _CountryList extends StatelessWidget {
  const _CountryList({required this.items});

  final List<Country> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return GridView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisExtent: 88,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => _CountryCard(country: items[i]),
          );
        }
        return ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: items.length,
          itemBuilder: (_, i) => _CountryCard(country: items[i]),
        );
      },
    );
  }
}

class _CountryCard extends StatelessWidget {
  const _CountryCard({required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CountryFlag(url: country.flagPng),
        title: Text(country.name.common),
        subtitle: Text(country.capital ?? country.region),
        onTap: () => Navigator.pushNamed(
          context,
          Routes.catalogueDetail,
          arguments: country,
        ),
      ),
    );
  }
}
