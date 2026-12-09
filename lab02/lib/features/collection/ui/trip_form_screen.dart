import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/date_label.dart';
import '../../../core/ui/error_message.dart';
import '../data/trip.dart';
import '../state/collection_notifier.dart';

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key, this.initial});

  final Trip? initial;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _country;
  late final TextEditingController _code;
  late final TextEditingController _start;
  late final TextEditingController _end;
  late final TextEditingController _budget;
  late final TextEditingController _notes;
  late DateTime _startDate;
  late DateTime _endDate;
  int? _rating;
  bool _dirty = false;
  bool _saving = false;

  bool get _isEdit => widget.initial?.id != null;

  @override
  void initState() {
    super.initState();
    final trip = widget.initial;
    final now = DateTime.now();
    _startDate = trip?.startDate ?? DateTime(now.year, now.month, now.day);
    _endDate = trip?.endDate ?? _startDate.add(const Duration(days: 7));
    _country = TextEditingController(text: trip?.countryName ?? '');
    _code = TextEditingController(text: trip?.countryCode ?? '');
    _start = TextEditingController(text: _startDate.label);
    _end = TextEditingController(text: _endDate.label);
    final budget = trip?.budget ?? 0;
    _budget = TextEditingController(text: budget == 0 ? '' : '$budget');
    _notes = TextEditingController(text: trip?.notes ?? '');
    _rating = trip?.rating;
  }

  @override
  void dispose() {
    _country.dispose();
    _code.dispose();
    _start.dispose();
    _end.dispose();
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) {
      setState(() => _dirty = true);
    }
  }

  Future<void> _pickDate({required bool start}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: start ? _startDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _dirty = true;
      if (start) {
        _startDate = picked;
        _start.text = picked.label;
      } else {
        _endDate = picked;
        _end.text = picked.label;
      }
    });
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your changes will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _saving = true);
    final notes = _notes.text.trim();
    final draft = Trip(
      id: widget.initial?.id,
      countryCode: _code.text.trim().toUpperCase(),
      countryName: _country.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      budget: double.parse(_budget.text.trim().replaceAll(',', '.')),
      notes: notes.isEmpty ? null : notes,
      rating: _rating,
    );
    final result = await context.read<CollectionNotifier>().save(draft);
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    final error = result.error;
    if (error != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(messageFor(error))));
      return;
    }
    Navigator.pop(context, result.saved);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmLeave();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_isEdit ? 'Edit trip' : 'New trip')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: _markDirty,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ..._textFields(),
                _ratingField(),
                const SizedBox(height: 24),
                _saveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _unfocus(PointerDownEvent _) =>
      FocusManager.instance.primaryFocus?.unfocus();

  List<Widget> _textFields() => [
    TextFormField(
      controller: _country,
      decoration: const InputDecoration(labelText: 'Country'),
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
      validator: (v) =>
          (v == null || v.trim().isEmpty) ? 'Enter a country' : null,
    ),
    TextFormField(
      controller: _code,
      decoration: const InputDecoration(labelText: 'Country code (3 letters)'),
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.characters,
      onTapOutside: _unfocus,
      validator: (v) =>
          (v == null || v.trim().length != 3) ? 'Use a 3-letter code' : null,
    ),
    TextFormField(
      controller: _start,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'Start date',
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: () => _pickDate(start: true),
    ),
    TextFormField(
      controller: _end,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'End date',
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: () => _pickDate(start: false),
      validator: (_) => _endDate.isBefore(_startDate)
          ? 'The end date must not be before the start date'
          : null,
    ),
    TextFormField(
      controller: _budget,
      decoration: const InputDecoration(labelText: 'Budget', prefixText: '\$ '),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      onTapOutside: _unfocus,
      validator: (v) {
        final value = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
        if (value == null) {
          return 'Enter a number';
        }
        if (value <= 0) {
          return 'The budget must be above zero';
        }
        return null;
      },
    ),
    TextFormField(
      controller: _notes,
      decoration: const InputDecoration(labelText: 'Notes (optional)'),
      maxLines: 3,
      textInputAction: TextInputAction.done,
      onTapOutside: _unfocus,
    ),
  ];

  Widget _ratingField() => DropdownButtonFormField<int?>(
    initialValue: _rating,
    decoration: const InputDecoration(labelText: 'Rating'),
    items: [
      const DropdownMenuItem<int?>(value: null, child: Text('No rating')),
      for (var i = 1; i <= 5; i++)
        DropdownMenuItem<int?>(value: i, child: Text('$i ★')),
    ],
    onChanged: (value) => setState(() {
      _rating = value;
      _dirty = true;
    }),
  );

  Widget _saveButton() => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: _saving ? null : _save,
      child: _saving
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save'),
    ),
  );
}
