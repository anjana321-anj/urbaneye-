import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/road_alert_model.dart';
import 'package:urban_eye/view/admin/widgets/road_alert_form.dart';
import 'package:urban_eye/view/alerts/road_alerts_screen.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/viewmodel/road_alert_view_model.dart';

/// Road Admin: publish and remove alerts.
class ManageRoadAlertsScreen extends StatelessWidget {
  const ManageRoadAlertsScreen({super.key});

  void _show(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _add(BuildContext context) async {
    final vm = context.read<RoadAlertViewModel>();
    final alert = await showDialog<RoadAlertModel>(
      context: context,
      builder: (_) => const RoadAlertForm(),
    );
    if (alert == null) return;
    final ok = await vm.addAlert(alert);
    if (!context.mounted) return;
    _show(context, ok ? 'Alert published' : 'Could not publish: ${vm.error}');
  }

  Future<void> _delete(BuildContext context, RoadAlertModel alert) async {
    final vm = context.read<RoadAlertViewModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Remove alert for ${alert.roadName}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true) return;
    final ok = await vm.deleteAlert(alert.id);
    if (!context.mounted) return;
    _show(context, ok ? 'Alert removed' : 'Could not remove: ${vm.error}');
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.road,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Manage road alerts')),
          body: RoadAlertList(onDelete: (alert) => _delete(context, alert)),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _add(context),
            icon: const Icon(Icons.add),
            label: const Text('New alert'),
          ),
        ),
      ),
    );
  }
}
