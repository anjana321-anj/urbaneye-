import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';

/// Filters by ward, date, status and type (US-15.3, US-22.3, US-30.3)
/// and sorting (US-35.3 severity / upvotes, US-56 priority by default).
void showDashboardFilterSheet(BuildContext context, DashboardConfig config) {
  final vm = context.read<AdminViewModel>();
  final f = vm.filter;
  int? ward = f.ward;
  String? status = f.status;
  String? type = f.type;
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
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Filter & sort",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            WardDropdown(
              value: ward,
              allowAll: true,
              onChanged: (v) => setSheet(() => ward = v),
            ),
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
                ])
                  DropdownMenuItem(value: s, child: Text(ReportStatus.label(s))),
              ],
              onChanged: (v) => setSheet(() => status = v),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              // ignore: deprecated_member_use
              value: type,
              isExpanded: true,
              decoration: InputDecoration(labelText: config.typeFilterLabel),
              items: [
                const DropdownMenuItem(value: null, child: Text("All")),
                for (final t in config.typeOptions)
                  DropdownMenuItem(value: t, child: Text(t)),
              ],
              onChanged: (v) => setSheet(() => type = v),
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
                  initialDateRange: from == null
                      ? null
                      : DateTimeRange(start: from!, end: to ?? from!),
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
              title: const Text("Urgent only"),
              value: urgentOnly,
              onChanged: (v) => setSheet(() => urgentOnly = v),
            ),
            const Text("Sort by", style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final s in config.sortOptions)
                  ChoiceChip(
                    label: Text(s.label),
                    selected: sortBy == s,
                    onSelected: (_) => setSheet(() => sortBy = s),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50)),
                    onPressed: () {
                      vm.applyFilter((f) {
                        f.clear();
                        f.sortBy = SortBy.priority;
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text("Reset"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PrimaryButton(
                    label: "Apply",
                    onPressed: () {
                      vm.applyFilter((f) {
                        f.ward = ward;
                        f.status = status;
                        f.type = type;
                        f.from = from;
                        f.to = to;
                        f.urgentOnly = urgentOnly;
                        f.sortBy = sortBy;
                      });
                      Navigator.pop(ctx);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
