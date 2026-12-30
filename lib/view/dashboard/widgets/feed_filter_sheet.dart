import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/viewmodel/feed_view_model.dart';

/// US-14.3: filter the feed by category, ward and status.
void showFeedFilterSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => const FeedFilterSheet(),
  );
}

class FeedFilterSheet extends StatefulWidget {
  const FeedFilterSheet({super.key});

  @override
  State<FeedFilterSheet> createState() => _FeedFilterSheetState();
}

class _FeedFilterSheetState extends State<FeedFilterSheet> {
  String? category;
  int? ward;
  String? status;

  static const List<String> _statuses = [
    ReportStatus.verified,
    ReportStatus.assigned,
    ReportStatus.inProgress,
    ReportStatus.forwarded,
    ReportStatus.resolved,
  ];

  @override
  void initState() {
    super.initState();
    final vm = context.read<FeedViewModel>();
    category = vm.category;
    ward = vm.ward;
    status = vm.status;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<FeedViewModel>();

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TText(
            "Filter feed",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String?>(
            // ignore: deprecated_member_use
            value: category,
            isExpanded: true,
            decoration: InputDecoration(labelText: tr("Category")),
            items: [
              const DropdownMenuItem(value: null, child: TText("All categories")),
              for (final c in Categories.all)
                DropdownMenuItem(value: c.key, child: Text(c.name)),
            ],
            onChanged: (value) => setState(() => category = value),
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
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: () {
                    vm.clearFilters();
                    Navigator.pop(context);
                  },
                  child: const TText("Clear"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: "Apply",
                  onPressed: () {
                    vm.setFilters(category: category, ward: ward, status: status);
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
