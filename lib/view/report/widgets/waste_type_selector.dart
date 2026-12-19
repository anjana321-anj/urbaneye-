import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Feature F04 - Waste Management
/// US-24 tag the type of waste (more than one allowed);
/// hazardous waste is marked high priority.
class WasteTypeSelector extends StatelessWidget {
  const WasteTypeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          "Type of waste",
          subtitle: "Select all that apply - helps the team bring the right vehicle",
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in Categories.wasteTypes)
              FilterChip(
                label: Text(tr(type)),
                selected: draft.wasteTypes.contains(type),
                avatar: type == Categories.hazardousWaste
                    ? const Icon(Icons.dangerous_outlined,
                        size: 16, color: AppColors.danger)
                    : null,
                onSelected: (_) => vm.toggleWasteType(type),
              ),
          ],
        ),
      ],
    );
  }
}
