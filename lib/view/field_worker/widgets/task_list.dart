import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/view/field_worker/task_detail_screen.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';

/// Open or completed tasks of the field worker, with a Navigate button.
class TaskList extends StatelessWidget {
  final List<ReportModel> tasks;
  final bool open;
  final Future<void> Function() onRefresh;

  const TaskList({
    super.key,
    required this.tasks,
    required this.open,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FieldWorkerViewModel>();

    if (vm.loading && tasks.isEmpty) return const ReportListShimmer();

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: tasks.isEmpty
          ? ListView(
              children: [
                const SizedBox(height: 80),
                EmptyState(
                  icon: open ? Icons.task_alt : Icons.history,
                  title: open ? "No open tasks" : "No completed tasks yet",
                  message: open
                      ? "New assignments appear here and as notifications."
                      : null,
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return ReportCard(
                  report: task,
                  showReporter: false,
                  trailing: open
                      ? IconButton(
                          tooltip: "Navigate",
                          icon: const Icon(Icons.directions, color: AppColors.primary),
                          onPressed: () => vm.navigateTo(task),
                        )
                      : null,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskDetailScreen(reportId: task.id),
                    ),
                  ).then((_) => onRefresh()),
                );
              },
            ),
    );
  }
}
