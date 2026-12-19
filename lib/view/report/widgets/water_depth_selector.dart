import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/report/widgets/water_depth_option.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Sprint 5 - US-44 Waterlogging report with depth:
/// ankle, knee, waist or above (waist or above = urgent).
class WaterDepthSelector extends StatelessWidget {
  const WaterDepthSelector({super.key});

  static IconData iconOf(String depth) {
    switch (depth) {
      case Categories.depthWaist:
        return Icons.pool;
      case Categories.depthKnee:
        return Icons.water;
      default:
        return Icons.water_drop_outlined;
    }
  }

  static Color colorOf(String depth) {
    switch (depth) {
      case Categories.depthWaist:
        return AppColors.danger;
      case Categories.depthKnee:
        return AppColors.warning;
      default:
        return AppColors.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final selected = vm.draft?.waterDepth;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          "How deep is the water?",
          subtitle: "Required · shown on the city map for 24 hours",
        ),
        Row(
          children: [
            for (final depth in Categories.waterDepths)
              Expanded(
                child: WaterDepthOption(
                  label: depth,
                  icon: iconOf(depth),
                  color: colorOf(depth),
                  selected: selected == depth,
                  onTap: () => vm.setWaterDepth(depth),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
