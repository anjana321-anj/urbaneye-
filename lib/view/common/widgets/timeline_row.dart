import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/timeline_entry.dart';

/// One stage of the status timeline: dot, line, title, date and who (US-12).
class TimelineRow extends StatelessWidget {
  final String title;
  final TimelineEntry? entry;
  final Color color;
  final bool isLast;

  const TimelineRow({
    super.key,
    required this.title,
    required this.entry,
    required this.color,
    required this.isLast,
  });

  bool get done => entry != null;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  height: 22,
                  width: 22,
                  decoration: BoxDecoration(
                    color: done ? color : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done ? color : AppColors.border,
                      width: 2,
                    ),
                  ),
                  child: done
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: done ? color : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: done ? AppColors.textDark : AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    done
                        ? "${DateFormat('d MMM yyyy, h:mm a').format(entry!.at)} · ${tr(entry!.byName)}"
                        : tr("Pending"),
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                  if (done && (entry!.remark ?? '').isNotEmpty)
                    Text(entry!.remark!, style: const TextStyle(fontSize: 12.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
