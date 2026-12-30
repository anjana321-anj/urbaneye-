import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// "★ 54" priority score shown on dashboard cards (US-56).
class ScoreBadge extends StatelessWidget {
  final int score;

  const ScoreBadge({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Text(
      "★ $score",
      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
    );
  }
}
