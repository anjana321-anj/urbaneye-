import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';

/// US-15.2: Verify (publishes to the feed) or Reject with a reason.
class VerifyRejectButtons extends StatelessWidget {
  final VoidCallback onVerify;
  final VoidCallback onReject;

  const VerifyRejectButtons({
    super.key,
    required this.onVerify,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: PrimaryButton(
              label: "Verify",
              icon: Icons.verified_outlined,
              color: AppColors.success,
              onPressed: onVerify,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: PrimaryButton(
              label: "Reject",
              icon: Icons.block,
              color: AppColors.danger,
              onPressed: onReject,
            ),
          ),
        ],
      ),
    );
  }
}
