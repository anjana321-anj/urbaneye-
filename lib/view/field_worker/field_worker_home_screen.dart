import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/field_worker/widgets/task_list.dart';
import 'package:urban_eye/view/notification/widgets/notification_bell.dart';
import 'package:urban_eye/view/profile/profile_screen.dart';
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

    final tasksPage = DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text("My tasks"),
          actions: const [NotificationBell()],
          bottom: TabBar(
            tabs: [
              Tab(text: "Open (${vm.openTasks.length})"),
              Tab(text: "Done (${vm.doneTasks.length})"),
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
          destinations: const [
            NavigationDestination(icon: Icon(Icons.task_outlined), label: "Tasks"),
            NavigationDestination(icon: Icon(Icons.person_outline), label: "Profile"),
          ],
        ),
      ),
    );
  }
}
