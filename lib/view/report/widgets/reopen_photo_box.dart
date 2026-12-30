import 'dart:io';

import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Tap to take the new photo for a reopen request (US-62).
class ReopenPhotoBox extends StatelessWidget {
  final File? photo;
  final VoidCallback onTap;

  const ReopenPhotoBox({super.key, required this.photo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.skyLight,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        clipBehavior: Clip.antiAlias,
        child: photo != null
            ? Image.file(photo!, fit: BoxFit.cover)
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 40, color: AppColors.primary),
                  SizedBox(height: 8),
                  TText("Take a new photo", style: TextStyle(color: AppColors.primary)),
                ],
              ),
      ),
    );
  }
}
