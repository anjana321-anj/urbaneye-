import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/notification_model.dart';

/// One row of the notification centre. Unread rows are highlighted.
class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final n = notification;
    return ListTile(
      tileColor: n.isRead ? Colors.white : AppColors.primary.withValues(alpha: 0.06),
      leading: CircleAvatar(
        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
        child: const Icon(
          Icons.notifications_active_outlined,
          color: AppColors.primary,
        ),
      ),
      title: Text(
        n.title,
        style: TextStyle(
          fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700,
        ),
      ),
      subtitle: Text(
        "${n.body}\n${DateFormat('d MMM, h:mm a').format(n.createdAt)}",
      ),
      isThreeLine: true,
      onTap: onTap,
    );
  }
}
