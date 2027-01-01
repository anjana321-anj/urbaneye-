import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-45: one flood-prone area - automatic (from reports) or added by admin.
class FloodAreaTile extends StatelessWidget {
  final FloodAreaModel area;
  final VoidCallback? onRemove;

  const FloodAreaTile({super.key, required this.area, this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.info.withValues(alpha: 0.12),
          child: const Icon(Icons.flood_outlined, color: AppColors.info),
        ),
        title: Text(area.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              area.isAuto
                  ? "${area.reportCount} ${tr("waterlogging reports")} · ${area.radiusMeters.round()} m"
                  : "${tr("Radius")} ${area.radiusMeters.round()} m · ${area.createdBy ?? ''}",
            ),
            const SizedBox(height: 4),
            area.isAuto
                ? const Pill("From reports", color: AppColors.info, icon: Icons.auto_awesome)
                : const Pill("Added by admin", color: AppColors.primary, icon: Icons.person_outline),
          ],
        ),
        isThreeLine: true,
        trailing: onRemove == null
            ? null
            : IconButton(
                tooltip: tr("Remove"),
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, color: AppColors.textGrey),
              ),
      ),
    );
  }
}
