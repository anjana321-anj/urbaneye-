import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/view/admin/widgets/date_range_button.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

/// US-69.2: filter all reports by department, ward, status, date, priority.
void showAllReportsFilterSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const AllReportsFilterSheet(),
  );
}

class AllReportsFilterSheet extends StatefulWidget {
  const AllReportsFilterSheet({super.key});

  @override
  State<AllReportsFilterSheet> createState() => _AllReportsFilterSheetState();
}

class _AllReportsFilterSheetState extends State<AllReportsFilterSheet> {
  String? department;
  int? ward;
  String? status;
  DateTimeRange? range;
  bool urgentOnly = false;
  SortBy sortBy = SortBy.priority;

  static const List<String> _statuses = [
    ...ReportStatus.adminSelectable,
    ReportStatus.forwarded,
    ReportStatus.withdrawn,
    ReportStatus.merged,
  ];

  @override
  void initState() {
    super.initState();
    final f = context.read<SuperAdminViewModel>().filter;
    department = f.department;
    ward = f.ward;
    status = f.status;
    range = f.from == null ? null : DateTimeRange(start: f.from!, end: f.to ?? f.from!);
    urgentOnly = f.urgentOnly;
    sortBy = f.sortBy;
  }

  void _apply() {
    context.read<SuperAdminViewModel>().applyFilter((f) {
      f.department = department;
      f.ward = ward;
      f.status = status;
      f.from = range?.start;
      f.to = range?.end;
      f.urgentOnly = urgentOnly;
      f.sortBy = sortBy;
    });
    Navigator.pop(context);
  }

  void _clear() {
    context.read<SuperAdminViewModel>().applyFilter((f) => f.clear());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            "Filter all reports",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            // ignore: deprecated_member_use
            value: department,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr("Department")),
            items: [
              const DropdownMenuItem(value: null, child: TText("All departments")),
              for (final c in Categories.all)
                DropdownMenuItem(value: c.key, child: Text(c.name)),
            ],
            onChanged: (value) => setState(() => department = value),
          ),
          const SizedBox(height: 12),
          WardDropdown(
            value: ward,
            allowAll: true,
            onChanged: (value) => setState(() => ward = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            // ignore: deprecated_member_use
            value: status,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr("Status")),
            items: [
              const DropdownMenuItem(value: null, child: TText("All statuses")),
              for (final s in _statuses)
                DropdownMenuItem(value: s, child: Text(ReportStatus.label(s))),
            ],
            onChanged: (value) => setState(() => status = value),
          ),
          const SizedBox(height: 12),
          DateRangeButton(range: range, onChanged: (value) => setState(() => range = value)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const TText("Urgent / high priority only"),
            value: urgentOnly,
            onChanged: (value) => setState(() => urgentOnly = value),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final s in SortBy.values)
                ChoiceChip(
                  label: Text(s.label),
                  selected: sortBy == s,
                  onSelected: (_) => setState(() => sortBy = s),
                ),
            ],
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: "Apply", onPressed: _apply),
          Center(
            child: TextButton(onPressed: _clear, child: const TText("Clear filters")),
          ),
        ],
      ),
    );
  }
}
