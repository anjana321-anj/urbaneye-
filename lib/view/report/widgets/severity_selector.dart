import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/report/widgets/severity_option.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Feature F06 - Road Condition
/// US-37 rate the damage: Minor, Major or Dangerous.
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
    final selected = vm.draft?.severity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle("How serious is it?", subtitle: "Required"),
        Row(
          children: [
            for (final s in Categories.severities)
              Expanded(
                child: SeverityOption(
                  label: s,
                  color: colorOf(s),
                  selected: selected == s,
                  onTap: () => vm.setSeverity(s),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
