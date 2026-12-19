import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-26: "Remind me at 7:00 AM" switch.
class ReminderSwitchCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const ReminderSwitchCard({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.alarm, color: AppColors.primary),
        title: const TText("Remind me at 7:00 AM"),
        subtitle: const TText("On every collection day of this ward"),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
