import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// Avatar, name, email and role / department / ward labels.
class ProfileHeaderCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback? onEdit;

  const ProfileHeaderCard({super.key, required this.user, this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.primary,
              child: Text(
                user.name.isEmpty ? "?" : user.name[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(user.email, style: const TextStyle(color: AppColors.textGrey)),
                  if (user.contact.isNotEmpty)
                    Text(user.contact, style: const TextStyle(color: AppColors.textGrey)),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      Pill(Roles.label(user.role), color: AppColors.primary),
                      if (user.department != null)
                        Pill(
                          Categories.byKey(user.department!).name,
                          color: AppColors.purple,
                        ),
                      if (user.homeWard != null)
                        Pill("Ward ${user.homeWard}", color: AppColors.success),
                    ],
                  ),
                ],
              ),
            ),
            if (onEdit != null)
              IconButton(onPressed: onEdit, icon: const Icon(Icons.edit_outlined)),
          ],
        ),
      ),
    );
  }
}
