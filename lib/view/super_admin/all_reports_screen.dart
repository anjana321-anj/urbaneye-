import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/view/admin/admin_report_detail_screen.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/common/widgets/report_card.dart';
import 'package:urban_eye/view/notification/notification_bell.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

/// Sprint 4 - US-69 Super Admin copy of all reports
/// Lists all reports across departments; filters by department, ward,
/// status, date and priority; opens any report with its full timeline.
class AllReportsScreen extends StatefulWidget {
  const AllReportsScreen({super.key});

  @override
  State<AllReportsScreen> createState() => _AllReportsScreenState();
}

class _AllReportsScreenState extends State<AllReportsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<SuperAdminViewModel>().getAllReports());
  }

  void _filters(SuperAdminViewModel vm) {
    final f = vm.filter;
    String? department = f.department;
    int? ward = f.ward;
    String? status = f.status;
    DateTime? from = f.from;
    DateTime? to = f.to;
    bool urgentOnly = f.urgentOnly;
    SortBy sortBy = f.sortBy;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Filter all reports",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                // ignore: deprecated_member_use
                value: department,
                isExpanded: true,
                decoration: const InputDecoration(labelText: "Department"),
                items: [
                  const DropdownMenuItem(value: null, child: Text("All departments")),
                  for (final c in Categories.all)
                    DropdownMenuItem(value: c.key, child: Text(c.name)),
                ],
                onChanged: (v) => setSheet(() => department = v),
              ),
              const SizedBox(height: 12),
              WardDropdown(
                  value: ward,
                  allowAll: true,
                  onChanged: (v) => setSheet(() => ward = v)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                // ignore: deprecated_member_use
                value: status,
                isExpanded: true,
                decoration: const InputDecoration(labelText: "Status"),
                items: [
                  const DropdownMenuItem(value: null, child: Text("All statuses")),
                  for (final s in [
                    ...ReportStatus.adminSelectable,
                    ReportStatus.forwarded,
                    ReportStatus.withdrawn,
                    ReportStatus.merged,
                  ])
                    DropdownMenuItem(value: s, child: Text(ReportStatus.label(s))),
                ],
                onChanged: (v) => setSheet(() => status = v),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                icon: const Icon(Icons.date_range),
                label: Text(from == null
                    ? "Any date"
                    : "${DateFormat('d MMM').format(from!)} - ${DateFormat('d MMM yyyy').format(to ?? from!)}"),
                onPressed: () async {
                  final range = await showDateRangePicker(
                    context: ctx,
                    firstDate: DateTime(2024),
                    lastDate: DateTime.now(),
                  );
                  if (range != null) {
                    setSheet(() {
                      from = range.start;
                      to = range.end;
                    });
                  }
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Urgent / high priority only"),
                value: urgentOnly,
                onChanged: (v) => setSheet(() => urgentOnly = v),
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final s in SortBy.values)
                    ChoiceChip(
                      label: Text(s.label),
                      selected: sortBy == s,
                      onSelected: (_) => setSheet(() => sortBy = s),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: "Apply",
                onPressed: () {
                  vm.applyFilter((f) {
                    f.department = department;
                    f.ward = ward;
                    f.status = status;
                    f.from = from;
                    f.to = to;
                    f.urgentOnly = urgentOnly;
                    f.sortBy = sortBy;
                  });
                  Navigator.pop(ctx);
                },
              ),
              TextButton(
                onPressed: () {
                  vm.applyFilter((f) => f.clear());
                  Navigator.pop(ctx);
                },
                child: const Center(child: Text("Clear filters")),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SuperAdminViewModel>();
    final reports = vm.reports;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text("All reports"),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: !vm.filter.isEmpty,
              smallSize: 8,
              child: const Icon(Icons.tune),
            ),
            onPressed: () => _filters(vm),
          ),
          const NotificationBell(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.getAllReports,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              CountCard(label: "Total", count: vm.total, color: AppColors.primary, icon: Icons.all_inbox_outlined),
              const SizedBox(width: 8),
              CountCard(label: "Pending", count: vm.pending, color: AppColors.warning, icon: Icons.pending_actions),
              const SizedBox(width: 8),
              CountCard(label: "Resolved", count: vm.resolved, color: AppColors.success, icon: Icons.check_circle_outline),
              const SizedBox(width: 8),
              CountCard(label: "Urgent", count: vm.urgent, color: AppColors.danger, icon: Icons.warning_amber_rounded),
            ]),
            const SizedBox(height: 12),
            Text("${reports.length} report(s) · sorted by ${vm.filter.sortBy.label}",
                style: const TextStyle(color: AppColors.textGrey)),
            const SizedBox(height: 8),
            if (vm.loading && reports.isEmpty)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (reports.isEmpty)
              const EmptyState(icon: Icons.inbox_outlined, title: "No reports")
            else
              for (final r in reports)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ReportCard(
                    report: r,
                    highlightDangerous: true,
                    extraInfo: [
                      Pill(Categories.byKey(r.department).adminTitle,
                          color: AppColors.textGrey),
                    ],
                    trailing: Text("★ ${r.priorityScore}",
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AdminReportDetailScreen(reportId: r.id)),
                    ).then((_) => vm.getAllReports()),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
