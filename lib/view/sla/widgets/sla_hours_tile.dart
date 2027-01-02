import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';

/// US-72.1: hours allowed to resolve one category / sub-category.
class SlaHoursTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final int hours;
  final ValueChanged<int> onChanged;
  final VoidCallback? onRemove;

  const SlaHoursTile({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.hours,
    required this.onChanged,
    this.onRemove,
  });

  static String format(int hours) {
    if (hours % 24 == 0) return "${hours ~/ 24} ${tr("day(s)")}";
    return "$hours ${tr("hours")}";
  }

  int _step(bool up) {
    if (up) return hours < 24 ? hours + 1 : hours + 12;
    return hours <= 24 ? (hours - 1).clamp(1, 24) : hours - 12;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(format(hours), style: const TextStyle(color: AppColors.primary)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: hours <= 1 ? null : () => onChanged(_step(false)),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            IconButton(
              onPressed: () => onChanged(_step(true)),
              icon: const Icon(Icons.add_circle_outline),
            ),
            if (onRemove != null)
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close, color: AppColors.textGrey),
              ),
          ],
        ),
      ),
    );
  }
}
