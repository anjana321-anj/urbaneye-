import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-08.2: each category shows its own sub-categories (from US-23, US-31,
/// US-36, US-42, US-43, US-48). Urgent ones carry a warning icon.
class SubCategorySelector extends StatelessWidget {
  const SubCategorySelector({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;
    final category = Categories.byKey(draft.category);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          draft.category == Categories.parking ? "Vehicle type" : "What is the problem?",
          subtitle: "Required",
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final sub in category.subCategories)
              ChoiceChip(
                label: Text(tr(sub)),
                selected: draft.subCategory == sub,
                selectedColor: category.color.withValues(alpha: 0.18),
                avatar: Categories.urgentSubCategories.contains(sub)
                    ? const Icon(Icons.warning_amber_rounded,
                        size: 16, color: AppColors.danger)
                    : null,
                onSelected: (_) => vm.setSubCategory(sub),
              ),
          ],
        ),
        if (vm.willBeUrgent)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Pill(
              "This report will be marked URGENT",
              color: AppColors.danger,
              icon: Icons.priority_high,
            ),
          ),
      ],
    );
  }
}
