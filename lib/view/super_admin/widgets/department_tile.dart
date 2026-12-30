import 'package:flutter/material.dart';
import 'package:urban_eye/constants/report_categories.dart';

/// Row that opens one department dashboard.
class DepartmentTile extends StatelessWidget {
  final ReportCategory category;
  final VoidCallback onTap;

  const DepartmentTile({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: category.color.withValues(alpha: 0.12),
          child: Icon(category.icon, color: category.color),
        ),
        title: Text(
          category.adminTitle,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(category.name),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
