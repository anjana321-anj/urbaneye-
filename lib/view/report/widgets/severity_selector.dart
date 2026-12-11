import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Feature F06 - Road Condition
/// US-37 Rate how serious the road damage is: Minor, Major, Dangerous.
class SeveritySelector extends StatelessWidget {
  const SeveritySelector({super.key});

  static Color colorOf(String severity) {
    switch (severity) {
      case Categories.severityDangerous:
        return AppColors.danger;
      case Categories.severityMajor:
        return AppColors.warning;
      default:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle("How serious is it?", subtitle: "Required"),
        Row(
          children: [
            for (final s in Categories.severities)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => vm.setSeverity(s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: draft.severity == s
                            ? colorOf(s).withValues(alpha: 0.15)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: draft.severity == s
                              ? colorOf(s)
                              : AppColors.border,
                          width: draft.severity == s ? 1.8 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.speed, color: colorOf(s)),
                          const SizedBox(height: 4),
                          Text(s,
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: colorOf(s))),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
