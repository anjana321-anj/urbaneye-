import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/view/admin/widgets/dashboard_config.dart';
import 'package:urban_eye/view/admin/widgets/date_range_button.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';

/// Filters by ward, date, status and type (US-15.3, US-22.3, US-30.3)
/// and sorting (US-35.3 severity / upvotes, US-56 priority by default).
void showDashboardFilterSheet(BuildContext context, DashboardConfig config) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => DashboardFilterSheet(config: config),
  );
}

class DashboardFilterSheet extends StatefulWidget {
  final DashboardConfig config;

  const DashboardFilterSheet({super.key, required this.config});

  @override
  State<DashboardFilterSheet> createState() => _DashboardFilterSheetState();
}

class _DashboardFilterSheetState extends State<DashboardFilterSheet> {
  int? ward;
  String? status;
  String? type;
  DateTimeRange? range;
  bool urgentOnly = false;
  SortBy sortBy = SortBy.priority;

  @override
  void initState() {
    super.initState();
    final f = context.read<AdminViewModel>().filter;
    ward = f.ward;
    status = f.status;
    type = f.type;
    range = f.from == null ? null : DateTimeRange(start: f.from!, end: f.to ?? f.from!);
    urgentOnly = f.urgentOnly;
    sortBy = f.sortBy;
  }

  void _apply() {
    context.read<AdminViewModel>().applyFilter((f) {
      f.ward = ward;
      f.showStatus(status);
      f.type = type;
      f.from = range?.start;
      f.to = range?.end;
      f.urgentOnly = urgentOnly;
      f.sortBy = sortBy;
    });
    Navigator.pop(context);
  }

  void _reset() {
    context.read<AdminViewModel>().applyFilter((f) {
      f.clear();
      f.sortBy = SortBy.priority;
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            "Filter & sort",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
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
              for (final s in [...ReportStatus.adminSelectable, ReportStatus.forwarded])
                DropdownMenuItem(value: s, child: Text(ReportStatus.label(s))),
            ],
            onChanged: (value) => setState(() => status = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            // ignore: deprecated_member_use
            value: type,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr(config.typeFilterLabel)),
            items: [
              const DropdownMenuItem(value: null, child: TText("All")),
              for (final t in config.typeOptions)
                DropdownMenuItem(value: t, child: Text(tr(t))),
            ],
            onChanged: (value) => setState(() => type = value),
          ),
          const SizedBox(height: 12),
          DateRangeButton(
            range: range,
            onChanged: (value) => setState(() => range = value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const TText("Urgent only"),
            value: urgentOnly,
            onChanged: (value) => setState(() => urgentOnly = value),
          ),
          const TText("Sort by", style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            children: [
              for (final s in config.sortOptions)
                ChoiceChip(
                  label: Text(s.label),
                  selected: sortBy == s,
                  onSelected: (_) => setState(() => sortBy = s),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  onPressed: _reset,
                  child: const TText("Reset"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: PrimaryButton(label: "Apply", onPressed: _apply)),
            ],
          ),
        ],
      ),
    );
  }
}
