import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/notification/widgets/notification_tile.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';
import 'package:urban_eye/viewmodel/notification_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-63.3: notifications are listed in the in-app notification centre;
/// tapping one opens the report.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<UserViewModel>().currentUser;
    if (user != null) {
      await context.read<NotificationViewModel>().getMyNotifications(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationViewModel>();
    final user = context.read<UserViewModel>().currentUser;
    final items = vm.notifications;

    Widget body;
    if (vm.loading && items.isEmpty) {
      body = const ListTileShimmer();
    } else if (items.isEmpty) {
      body = ListView(
        children: const [
          SizedBox(height: 80),
          EmptyState(
            icon: Icons.notifications_none,
            title: "No notifications yet",
            message: "You will be notified whenever a report changes status.",
          ),
        ],
      );
    } else {
      body = ListView.separated(
        itemCount: items.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final n = items[index];
          return NotificationTile(
            notification: n,
            onTap: () {
              vm.markAsRead(n);
              if (n.reportId != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportDetailScreen(reportId: n.reportId!),
                  ),
                );
              }
            },
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const TText("Notifications"),
        actions: [
          if (vm.unreadCount > 0 && user != null)
            TextButton(
              onPressed: () => vm.markAllAsRead(user.id),
              child: const TText("Mark all read"),
            ),
        ],
      ),
      body: RefreshIndicator(onRefresh: _load, child: body),
    );
  }
}
