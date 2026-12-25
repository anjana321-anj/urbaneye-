import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';

/// US-28.2: working hours of a truck; the driver's GPS is shared only
/// between these times.
class WorkingHoursFields extends StatelessWidget {
  final String start;
  final String end;
  final ValueChanged<String> onStartChanged;
  final ValueChanged<String> onEndChanged;

  const WorkingHoursFields({
    super.key,
    required this.start,
    required this.end,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  static String _format(TimeOfDay t) =>
      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

  static TimeOfDay _parse(String hhmm) {
    final p = hhmm.split(':');
    return TimeOfDay(
      hour: int.tryParse(p.first) ?? 6,
      minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0,
    );
  }

  Future<void> _pick(BuildContext context, String current, ValueChanged<String> onPicked) async {
    final picked = await showTimePicker(context: context, initialTime: _parse(current));
    if (picked != null) onPicked(_format(picked));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          "Working hours",
          subtitle: "The driver's location is shared only in these hours",
        ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pick(context, start, onStartChanged),
                icon: const Icon(Icons.wb_sunny_outlined),
                label: Text("${tr("Start")}: $start"),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pick(context, end, onEndChanged),
                icon: const Icon(Icons.nights_stay_outlined),
                label: Text("${tr("End")}: $end"),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
