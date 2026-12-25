import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-10.1: a report saved on the phone, labelled "Pending upload".
/// Shows the original capture time and location (US-10.4).
class PendingUploadCard extends StatelessWidget {
  final PendingReport item;
  final VoidCallback? onDelete;

  const PendingUploadCard({super.key, required this.item, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final category = Categories.byKey(item.category);
    final hasPhoto = item.photoPaths.isNotEmpty && File(item.photoPaths.first).existsSync();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 64,
                width: 64,
                child: hasPhoto
                    ? Image.file(File(item.photoPaths.first), fit: BoxFit.cover)
                    : Container(
                        color: category.color.withValues(alpha: 0.12),
                        child: Icon(
                          item.videoPath != null ? Icons.videocam : category.icon,
                          color: category.color,
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Pill("Pending upload", color: AppColors.warning, icon: Icons.cloud_upload_outlined),
                  const SizedBox(height: 6),
                  Text(
                    "${category.name} · ${tr(item.subCategory)}",
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "${tr("Captured")}: ${DateFormat('d MMM, h:mm a').format(item.capturedAt)}",
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                  ),
                  if (item.latitude != null)
                    Text(
                      "${tr("Location")}: ${item.address.isEmpty ? '${item.latitude!.toStringAsFixed(5)}, ${item.longitude!.toStringAsFixed(5)}' : item.address}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.textGrey),
                    ),
                  if (item.lastError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        "${tr("Last try failed")}: ${item.lastError}",
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.danger),
                      ),
                    ),
                ],
              ),
            ),
            if (onDelete != null)
              IconButton(
                tooltip: tr("Delete"),
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: AppColors.textGrey),
              ),
          ],
        ),
      ),
    );
  }
}
