import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/pole_model.dart';

/// One street light pole in the Streetlight Admin list (US-32).
class PoleTile extends StatelessWidget {
  final PoleModel pole;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const PoleTile({
    super.key,
    required this.pole,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.warning.withValues(alpha: 0.15),
          child: const Icon(Icons.qr_code_2, color: AppColors.textDark),
        ),
        title: Text(pole.poleId, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          "${tr("Ward")} ${pole.ward}${pole.address.isEmpty ? '' : ' · ${pole.address}'}",
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          tooltip: tr("Remove"),
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline, color: AppColors.textGrey),
        ),
      ),
    );
  }
}
