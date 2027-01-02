import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_language.dart';

/// US-39.1: start and end date of a road closure.
class ClosureDatesCard extends StatelessWidget {
  final DateTime start;
  final DateTime end;
  final ValueChanged<DateTime> onStartChanged;
  final ValueChanged<DateTime> onEndChanged;

  const ClosureDatesCard({
    super.key,
    required this.start,
    required this.end,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  Future<void> _pick(BuildContext context, DateTime current, ValueChanged<DateTime> onPicked) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 30)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('d MMM yyyy');
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pick(context, start, onStartChanged),
            icon: const Icon(Icons.play_circle_outline),
            label: Text("${tr("From")} ${format.format(start)}"),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pick(context, end, onEndChanged),
            icon: const Icon(Icons.stop_circle_outlined),
            label: Text("${tr("To")} ${format.format(end)}"),
          ),
        ),
      ],
    );
  }
}
