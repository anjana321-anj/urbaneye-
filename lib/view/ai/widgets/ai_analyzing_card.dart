import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Shimmer shown while the on-device AI looks at the photo (max 5 s).
class AiAnalyzingCard extends StatelessWidget {
  const AiAnalyzingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.skyLight,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Shimmer.fromColors(
              baseColor: AppColors.primary,
              highlightColor: AppColors.accent.withValues(alpha: 0.3),
              child: const Icon(Icons.auto_awesome, size: 30),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: TText("AI is looking at your photo..."),
            ),
          ],
        ),
      ),
    );
  }
}
