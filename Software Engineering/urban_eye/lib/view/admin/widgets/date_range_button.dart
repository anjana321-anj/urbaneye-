import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Button that opens a date range picker ("Any date" when empty).
class DateRangeButton extends StatelessWidget {
  final DateTimeRange? range;
  final ValueChanged<DateTimeRange?> onChanged;

  const DateRangeButton({super.key, required this.range, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final label = range == null
        ? "Any date"
        : "${DateFormat('d MMM').format(range!.start)} - ${DateFormat('d MMM yyyy').format(range!.end)}";

    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
      icon: const Icon(Icons.date_range),
      label: Text(label),
      onPressed: () async {
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2024),
          lastDate: DateTime.now(),
          initialDateRange: range,
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}
