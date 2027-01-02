import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Colour legend: severity of road reports, waterlogging,
/// road closures (US-39) and flood-prone areas (US-45).
class MapLegend extends StatelessWidget {
  const MapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _LegendRow(color: AppColors.success, label: "Minor"),
            _LegendRow(color: AppColors.warning, label: "Major"),
            _LegendRow(color: AppColors.danger, label: "Dangerous"),
            _LegendRow(color: AppColors.accent, label: "Waterlogging"),
            _LegendRow(color: AppColors.danger, label: "Road closed"),
            _LegendRow(color: AppColors.info, label: "Flood-prone area"),
            _LegendRow(color: AppColors.danger, label: "No-parking zone"),
          ],
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendRow({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 12,
            width: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          TText(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
