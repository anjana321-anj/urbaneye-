import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-04.3: tells a blocked citizen why reporting does not work.
class BlockedBanner extends StatelessWidget {
  const BlockedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserViewModel>().currentUser;
    if (user == null || !user.isBlocked) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.block, color: AppColors.danger),
          SizedBox(width: 10),
          Expanded(
            child: TText(
              "Your account is blocked and cannot submit reports. Contact the municipality.",
            ),
          ),
        ],
      ),
    );
  }
}
