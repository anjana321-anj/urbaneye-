import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/field_worker/task_detail_screen.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';

/// Sprint 3 - US-71 Field worker app with tasks and navigation.
/// The field worker sees only tasks assigned to them.
class FieldWorkerHomeScreen extends StatefulWidget {
  const FieldWorkerHomeScreen({super.key});

  @override
  State<FieldWorkerHomeScreen> createState() => _FieldWorkerHomeScreenState();
}

class _FieldWorkerHomeScreenState extends State<FieldWorkerHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<AuthViewModel>().currentUser;
    if (user != null) {
      await context.read<FieldWorkerViewModel>().getMyTasks(user.id);
    }
  }

  Widget _list(List<ReportModel> tasks, FieldWorkerViewModel vm, bool open) {
    if (vm.loading && tasks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: tasks.isEmpty
          ? ListView(children: [
              const SizedBox(height: 80),
              EmptyState(
                icon: open ? Icons.task_alt : Icons.history,
                title: open ? "No open tasks" : "No completed tasks yet",
                message: open ? "New assignments appear here." : null,
              ),
            ])
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final t = tasks[i];
                return ReportCard(
                  report: t,
                  showReporter: false,
                  trailing: open
                      ? IconButton(
                          tooltip: "Navigate",
                          icon: const Icon(Icons.directions, color: AppColors.primary),
                          onPressed: () => vm.navigateTo(t),
                        )
                      : null,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => TaskDetailScreen(reportId: t.id)),
                  ).then((_) => _load()),
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FieldWorkerViewModel>();

    return RoleGuard(
      allowed: const [Roles.fieldWorker],
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Text("My tasks"),
            bottom: TabBar(tabs: [
              Tab(text: "Open (${vm.openTasks.length})"),
              Tab(text: "Done (${vm.doneTasks.length})"),
            ]),
          ),
          body: TabBarView(children: [
            _list(vm.openTasks, vm, true),
            _list(vm.doneTasks, vm, false),
          ]),
        ),
      ),
    );
  }
}
