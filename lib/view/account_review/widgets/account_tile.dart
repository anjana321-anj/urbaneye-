import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// US-04: one citizen account with its fake-report count and status.
class AccountTile extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const AccountTile({super.key, required this.user, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: (user.isBlocked ? AppColors.danger : AppColors.warning)
              .withValues(alpha: 0.12),
          child: Icon(
            user.isBlocked ? Icons.block : Icons.flag_outlined,
            color: user.isBlocked ? AppColors.danger : AppColors.warning,
          ),
        ),
        title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: [
                Pill(
                  "${user.fakeCount} ${tr("fake report(s)")}",
                  color: user.fakeCount > 0 ? AppColors.danger : AppColors.textGrey,
                ),
                if (user.isBlocked)
                  const Pill("Blocked", color: AppColors.danger, icon: Icons.block)
                else if (user.flaggedForReview)
                  const Pill("Flagged for review", color: AppColors.warning),
              ],
            ),
          ],
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
