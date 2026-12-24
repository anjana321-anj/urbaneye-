import 'package:flutter/material.dart';
import 'package:urban_eye/model/road_alert_model.dart';

/// Dialog that returns a new alert, or null when cancelled.
class RoadAlertForm extends StatefulWidget {
  const RoadAlertForm({super.key});

  @override
  State<RoadAlertForm> createState() => _RoadAlertFormState();
}

class _RoadAlertFormState extends State<RoadAlertForm> {
  final _formKey = GlobalKey<FormState>();
  final _road = TextEditingController();
  final _ward = TextEditingController();
  final _details = TextEditingController();
  String _type = RoadAlertModel.closure;
  DateTimeRange? _dates;
  bool _dateMissing = false;

  @override
  void dispose() {
    _road.dispose();
    _ward.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      initialDateRange: _dates,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dates = picked;
      _dateMissing = false;
    });
  }

  void _submit() {
    final valid = _formKey.currentState!.validate();
    setState(() => _dateMissing = _dates == null);
    if (!valid || _dates == null) return;

    final end = _dates!.end;
    Navigator.pop(
      context,
      RoadAlertModel(
        type: _type,
        roadName: _road.text.trim(),
        description: _details.text.trim(),
        ward: int.parse(_ward.text.trim()),
        startsAt: _dates!.start,
        endsAt: DateTime(end.year, end.month, end.day, 23, 59, 59),
      ),
    );
  }

  String? _required(String? v) =>
      v == null || v.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);

    return AlertDialog(
      title: const Text('New road alert'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in [
                      RoadAlertModel.closure,
                      RoadAlertModel.repair
                    ])
                      ChoiceChip(
                        label: Text(t),
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                      ),
                  ],
                ),
                TextFormField(
                  controller: _road,
                  decoration: const InputDecoration(labelText: 'Road name'),
                  validator: _required,
                ),
                TextFormField(
                  controller: _ward,
                  decoration: const InputDecoration(labelText: 'Ward number'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    return n == null || n < 1 ? 'Enter a valid ward' : null;
                  },
                ),
                TextFormField(
                  controller: _details,
                  decoration: const InputDecoration(labelText: 'Details'),
                  maxLines: 3,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pickDates,
                  icon: const Icon(Icons.date_range),
                  label: Text(_dates == null
                      ? 'Choose dates'
                      : '${format.formatShortDate(_dates!.start)} - '
                          '${format.formatShortDate(_dates!.end)}'),
                ),
                if (_dateMissing)
                  const Text('Choose the dates',
                      style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Publish')),
      ],
    );
  }
}
