import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes.dart';
import '../../../core/ui/empty_view.dart';
import '../../../core/ui/error_message.dart';
import '../../../core/ui/error_view.dart';
import '../../../core/ui/loading_view.dart';
import '../data/trip.dart';
import '../state/collection_notifier.dart';

enum _TripAction { edit, delete }

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  Future<void> _openForm(BuildContext context, [Trip? trip]) async {
    final saved = await Navigator.pushNamed<Trip>(
      context,
      Routes.tripForm,
      arguments: trip,
    );
    if (saved == null || !context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${saved.countryName} saved.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context),
        tooltip: 'Add a trip',
        child: const Icon(Icons.add),
      ),
      body: _CollectionBody(onOpenForm: _openForm),
    );
  }
}

class _CollectionBody extends StatelessWidget {
  const _CollectionBody({required this.onOpenForm});

  final Future<void> Function(BuildContext, [Trip?]) onOpenForm;

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CollectionNotifier>();
    Future<void> reload() => context.read<CollectionNotifier>().load();

    final error = notifier.error;
    if (notifier.isLoading) {
      return const LoadingView();
    }
    if (error != null) {
      return ErrorView(error: error, onRetry: reload);
    }
    if (notifier.items.isEmpty) {
      return EmptyView(
        message: 'No trips yet. Plan your first one.',
        actionLabel: 'Add a trip',
        onAction: () => onOpenForm(context),
      );
    }
    return RefreshIndicator(
      onRefresh: reload,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: notifier.items.length,
        itemBuilder: (context, i) => _TripTile(
          trip: notifier.items[i],
          busy: notifier.isBusy,
          onEdit: () => onOpenForm(context, notifier.items[i]),
        ),
      ),
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({
    required this.trip,
    required this.busy,
    required this.onEdit,
  });

  final Trip trip;
  final bool busy;
  final VoidCallback onEdit;

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('${trip.countryName} will be removed from your trips.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) {
      return;
    }
    final error = await context.read<CollectionNotifier>().remove(trip);
    if (error == null || !context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(messageFor(error))));
  }

  @override
  Widget build(BuildContext context) {
    final status = trip.statusAt(DateTime.now()).label;
    final rating = trip.rating;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(child: Text(trip.countryCode)),
        title: Text(trip.countryName),
        subtitle: Text(
          '${trip.nights} nights · $status · \$${trip.budget.toStringAsFixed(0)}'
          '${rating == null ? '' : ' · $rating ★'}',
        ),
        onTap: onEdit,
        trailing: PopupMenuButton<_TripAction>(
          enabled: !busy,
          onSelected: (action) {
            switch (action) {
              case _TripAction.edit:
                onEdit();
              case _TripAction.delete:
                _confirmDelete(context);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: _TripAction.edit, child: Text('Edit')),
            PopupMenuItem(value: _TripAction.delete, child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
