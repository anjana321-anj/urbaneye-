import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/field_worker/widgets/task_list.dart';
import 'package:urban_eye/view/notification/widgets/notification_bell.dart';
import 'package:urban_eye/view/profile/profile_screen.dart';
import 'package:urban_eye/view/truck/driver_duty_screen.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 3 - US-71 Field worker app with tasks and navigation.
/// The field worker sees only the tasks assigned to them.
class FieldWorkerHomeScreen extends StatefulWidget {
  const FieldWorkerHomeScreen({super.key});

  @override
  State<FieldWorkerHomeScreen> createState() => _FieldWorkerHomeScreenState();
}

class _FieldWorkerHomeScreenState extends State<FieldWorkerHomeScreen> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<UserViewModel>().currentUser;
    if (user != null) {
      await context.read<FieldWorkerViewModel>().getMyTasks(user.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FieldWorkerViewModel>();
    final isWaste =
        context.watch<UserViewModel>().currentUser?.department == Categories.waste;

    final tasksPage = DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const TText("My tasks"),
          actions: [
            // US-27: Waste field workers drive the garbage trucks
            if (isWaste)
              IconButton(
                tooltip: "Truck duty",
                icon: const Icon(Icons.local_shipping_outlined),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DriverDutyScreen()),
                ),
              ),
            const NotificationBell(),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: "${tr("Open")} (${vm.openTasks.length})"),
              Tab(text: "${tr("Done")} (${vm.doneTasks.length})"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            TaskList(tasks: vm.openTasks, open: true, onRefresh: _load),
            TaskList(tasks: vm.doneTasks, open: false, onRefresh: _load),
          ],
        ),
      ),
    );

    return RoleGuard(
      allowed: const [Roles.fieldWorker],
      child: Scaffold(
        body: IndexedStack(
          index: selectedIndex,
          children: [tasksPage, const ProfileScreen()],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (index) => setState(() => selectedIndex = index),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.task_outlined), label: tr("Tasks")),
            NavigationDestination(icon: const Icon(Icons.person_outline), label: tr("Profile")),
          ],
        ),
      ),
    );
  }
}
