import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-12: "I face this too" upvote action button.
class UpvoteButton extends StatelessWidget {
  final int count;
  final bool isUpvoted;
  final VoidCallback onTap;

  const UpvoteButton({
    super.key,
    required this.count,
    required this.isUpvoted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isUpvoted ? AppColors.primary.withAlpha(25) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUpvoted ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isUpvoted ? Icons.thumb_up : Icons.thumb_up_outlined,
              size: 16,
              color: isUpvoted ? AppColors.primary : Colors.grey.shade700,
            ),
            const SizedBox(width: 6),
            Text(
              "I face this too ($count)",
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isUpvoted ? FontWeight.bold : FontWeight.w500,
                color: isUpvoted ? AppColors.primary : Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
