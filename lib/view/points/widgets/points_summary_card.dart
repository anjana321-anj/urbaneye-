import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/civic_badge.dart';

/// US-60: total points and progress to the next badge.
class PointsSummaryCard extends StatelessWidget {
  final int points;
  final VoidCallback? onTap;

  const PointsSummaryCard({super.key, required this.points, this.onTap});

  @override
  Widget build(BuildContext context) {
    final next = CivicBadge.next(points);
    final unlocked = CivicBadge.unlocked(points);

    return Card(
      color: AppColors.primaryDark,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    unlocked.isEmpty ? "⭐" : unlocked.last.icon,
                    style: const TextStyle(fontSize: 30),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "$points ${tr("civic points")}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          unlocked.isEmpty ? tr("No badge yet") : tr(unlocked.last.name),
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  if (onTap != null) const Icon(Icons.chevron_right, color: Colors.white),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: CivicBadge.progress(points),
                  minHeight: 8,
                  color: AppColors.warning,
                  backgroundColor: Colors.white24,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                next == null
                    ? tr("All badges unlocked!")
                    : "${next.points - points} ${tr("points to")} ${tr(next.name)}",
                style: const TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
