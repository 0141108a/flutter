import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/routes.dart';
import '../../collection/data/trip.dart';
import '../data/country.dart';
import 'country_flag.dart';

class CatalogueDetailScreen extends StatelessWidget {
  const CatalogueDetailScreen({super.key, required this.country});

  final Country country;

  Future<void> _openWikipedia(BuildContext context) async {
    final uri = Uri.https(
      'en.wikipedia.org',
      '/wiki/${country.name.common.replaceAll(' ', '_')}',
    );
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the browser.')),
      );
    }
  }

  Future<void> _addToTrips(BuildContext context) async {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final draft = Trip(
      countryCode: country.code,
      countryName: country.name.common,
      startDate: start,
      endDate: start.add(const Duration(days: 7)),
      budget: 0,
    );
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: draft,
    );
    if (saved == null || !context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${saved.countryName} added to your trips.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: CountryFlag(url: country.flagPng, width: 160)),
          const SizedBox(height: 16),
          Text(country.name.common, style: textTheme.headlineSmall),
          Text(country.name.official, style: textTheme.bodyMedium),
          const Divider(height: 32),
          _Fact(label: 'Capital', value: country.capital ?? 'n/a'),
          _Fact(label: 'Region', value: country.region),
          _Fact(label: 'Population', value: _grouped(country.population)),
          _Fact(label: 'Code', value: country.code),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => _addToTrips(context),
            icon: const Icon(Icons.add),
            label: const Text('Add to my trips'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _openWikipedia(context),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Read on Wikipedia'),
          ),
        ],
      ),
    );
  }
}

String _grouped(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
