import 'package:flutter/material.dart';

/// US-33: Staff allocation and dispatch management panel for Waste Admin.
class WasteStaffDispatchPanel extends StatelessWidget {
  final String staffName;
  final String assignedWard;
  final int activeTaskCount;
  final VoidCallback onAssignTask;

  const WasteStaffDispatchPanel({
    super.key,
    required this.staffName,
    required this.assignedWard,
    required this.activeTaskCount,
    required this.onAssignTask,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.person),
        ),
        title: Text(staffName, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Assigned: $assignedWard | Active Tasks: $activeTaskCount"),
        trailing: OutlinedButton(
          onPressed: onAssignTask,
          child: const Text("Dispatch"),
        ),
      ),
    );
  }
}
