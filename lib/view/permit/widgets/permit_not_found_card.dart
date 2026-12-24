import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// US-51.3: no permit was found -> "Report this building".
class PermitNotFoundCard extends StatelessWidget {
  final VoidCallback onReport;

  const PermitNotFoundCard({super.key, required this.onReport});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.danger.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Icon(Icons.gpp_maybe_outlined, size: 48, color: AppColors.danger),
            const SizedBox(height: 8),
            const TText(
              "No permit found",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const TText(
              "This building may not have an approved permit. You can report it to the Construction Admin.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: "Report this building",
              icon: Icons.report_outlined,
              color: AppColors.danger,
              onPressed: onReport,
            ),
          ],
        ),
      ),
    );
  }
}
