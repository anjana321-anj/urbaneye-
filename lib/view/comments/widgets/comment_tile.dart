import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/comment_model.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';

/// One comment bubble. Admins get a hide / show button (US-59.3).
class CommentTile extends StatelessWidget {
  final CommentModel comment;
  final bool isMine;
  final VoidCallback? onToggleHidden;

  const CommentTile({
    super.key,
    required this.comment,
    required this.isMine,
    this.onToggleHidden,
  });

  @override
  Widget build(BuildContext context) {
    final name = tr(comment.displayName);
    return Opacity(
      opacity: comment.isHidden ? 0.55 : 1,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMine ? AppColors.skyLight : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: comment.isAnonymous
                  ? AppColors.textGrey.withValues(alpha: 0.15)
                  : AppColors.primary.withValues(alpha: 0.12),
              child: comment.isAnonymous
                  ? const Icon(Icons.visibility_off_outlined,
                      size: 18, color: AppColors.textGrey)
                  : Text(
                      name.isEmpty ? "?" : name[0].toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        DateFormat('d MMM, h:mm a').format(comment.createdAt),
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(comment.text, style: const TextStyle(height: 1.35)),
                  if (comment.isHidden)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Pill("Hidden from public", color: AppColors.danger),
                    ),
                ],
              ),
            ),
            if (onToggleHidden != null)
              IconButton(
                tooltip: tr(comment.isHidden ? "Show comment" : "Hide comment"),
                onPressed: onToggleHidden,
                icon: Icon(
                  comment.isHidden ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.danger,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
