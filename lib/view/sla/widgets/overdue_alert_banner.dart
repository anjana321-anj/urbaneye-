import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/sla/overdue_reports_screen.dart';
import 'package:urban_eye/viewmodel/sla_view_model.dart';

/// US-72.3: dashboard alert for the Super Admin about overdue reports.
class OverdueAlertBanner extends StatefulWidget {
  const OverdueAlertBanner({super.key});

  @override
  State<OverdueAlertBanner> createState() => _OverdueAlertBannerState();
}

class _OverdueAlertBannerState extends State<OverdueAlertBanner> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<SlaViewModel>().loadOverdue(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SlaViewModel>();
    final count = vm.overdue.length;
    if (!vm.overdueLoaded || count == 0) return const SizedBox.shrink();

    return Card(
      color: AppColors.danger,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.alarm, color: Colors.white),
        title: Text(
          "$count ${tr("report(s) past the deadline")}",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          tr("Escalated to you - tap to see them"),
          style: const TextStyle(color: Colors.white70),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const OverdueReportsScreen()),
        ).then((_) => vm.loadOverdue()),
      ),
    );
  }
}
