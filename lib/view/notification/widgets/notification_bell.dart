import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/notification/notification_screen.dart';
import 'package:urban_eye/viewmodel/notification_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// App bar bell with the unread count (US-63).
class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key});

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<UserViewModel>().currentUser;
      if (user != null) {
        context.read<NotificationViewModel>().getMyNotifications(user.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final unread = context.watch<NotificationViewModel>().unreadCount;
    return IconButton(
      tooltip: "Notifications",
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotificationScreen()),
      ),
      icon: Badge(
        isLabelVisible: unread > 0,
        label: Text(unread > 9 ? "9+" : "$unread"),
        child: const Icon(Icons.notifications_none),
      ),
    );
  }
}
