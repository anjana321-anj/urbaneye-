import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/schedule_model.dart';

/// Edits one collection slot: weekday + start time + end time.
/// Changes the [slot] object directly and calls [onChanged].
class SlotEditorCard extends StatelessWidget {
  final ScheduleSlot slot;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  const SlotEditorCard({
    super.key,
    required this.slot,
    required this.onChanged,
    required this.onRemove,
  });

  String _format(TimeOfDay t) =>
      "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";

  TimeOfDay _parse(String s) {
    final parts = s.split(":");
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  Future<void> _pickTime(BuildContext context, bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parse(start ? slot.startTime : slot.endTime),
    );
    if (picked == null) return;
    if (start) {
      slot.startTime = _format(picked);
    } else {
      slot.endTime = _format(picked);
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    // ignore: deprecated_member_use
                    value: slot.day,
                    decoration: InputDecoration(labelText: tr("Day")),
                    items: [
                      for (final d in ScheduleSlot.weekDays)
                        DropdownMenuItem(value: d, child: Text(d)),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      slot.day = value;
                      onChanged();
                    },
                  ),
                ),
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickTime(context, true),
                    icon: const Icon(Icons.schedule),
                    label: Text("From ${slot.startTime}"),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickTime(context, false),
                    icon: const Icon(Icons.schedule),
                    label: Text("To ${slot.endTime}"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
