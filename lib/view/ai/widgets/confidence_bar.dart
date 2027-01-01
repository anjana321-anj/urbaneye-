import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';

/// How sure the AI is (0-100%).
class ConfidenceBar extends StatelessWidget {
  final double confidence;

  const ConfidenceBar({super.key, required this.confidence});

  @override
  Widget build(BuildContext context) {
    final color = confidence >= 0.8
        ? AppColors.success
        : (confidence >= 0.5 ? AppColors.warning : AppColors.danger);
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: confidence,
              minHeight: 8,
              color: color,
              backgroundColor: AppColors.border,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          "${(confidence * 100).round()}% ${tr("sure")}",
          style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
