import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/civic_badge.dart';

/// US-60.2: a badge, unlocked (coloured) or locked (grey).
class BadgeTile extends StatelessWidget {
  final CivicBadge badge;
  final bool unlocked;

  const BadgeTile({super.key, required this.badge, required this.unlocked});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        color: unlocked ? AppColors.warning.withValues(alpha: 0.12) : AppColors.background,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Opacity(
                opacity: unlocked ? 1 : 0.3,
                child: Text(badge.icon, style: const TextStyle(fontSize: 34)),
              ),
              const SizedBox(height: 6),
              Text(
                tr(badge.name),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
              Text(
                unlocked ? tr("Unlocked") : "${badge.points} ${tr("points")}",
                style: TextStyle(
                  fontSize: 11.5,
                  color: unlocked ? AppColors.success : AppColors.textGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
