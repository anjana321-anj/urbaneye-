import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/admin/widgets/duplicate_card.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/report_list_shimmer.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 2 - US-55 Duplicate report merging
/// Reports of the same category within 50 m and 7 days are suggested; the
/// merged issue shows the number of reporters and all of them get updates.
class DuplicatesScreen extends StatefulWidget {
  final ReportModel parent;

  const DuplicatesScreen({super.key, required this.parent});

  @override
  State<DuplicatesScreen> createState() => _DuplicatesScreenState();
}

class _DuplicatesScreenState extends State<DuplicatesScreen> {
  final Set<String> chosen = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<AdminViewModel>();
      await vm.findDuplicates(widget.parent);
      if (!mounted) return;
      setState(() => chosen.addAll(vm.duplicates.map((d) => d.id)));
    });
  }

  void _toggle(String id) {
    setState(() {
      if (!chosen.remove(id)) chosen.add(id);
    });
  }

  Future<void> _merge(AdminViewModel vm) async {
    final actor = context.read<UserViewModel>().currentUser!;
    final selected = vm.duplicates.where((d) => chosen.contains(d.id)).toList();
    final ok = await vm.merge(widget.parent, selected, actor);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: tr("${selected.length} report(s) merged"));
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not merge"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final duplicates = vm.duplicates;

    Widget body;
    if (vm.loading && duplicates.isEmpty) {
      body = const ReportListShimmer(count: 3);
    } else if (duplicates.isEmpty) {
      body = const EmptyState(
        icon: Icons.check_circle_outline,
        title: "No duplicates found",
        message: "No open report of this category within 50 m and 7 days.",
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "Keeping ${widget.parent.trackingId}. Selected reports will be merged into it.",
            style: const TextStyle(color: AppColors.textGrey),
          ),
          const SizedBox(height: 12),
          for (final d in duplicates)
            DuplicateCard(
              parent: widget.parent,
              duplicate: d,
              selected: chosen.contains(d.id),
              onToggle: () => _toggle(d.id),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const TText("Possible duplicates")),
      bottomNavigationBar: duplicates.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: PrimaryButton(
                  label: "Merge ${chosen.length} into ${widget.parent.trackingId}",
                  icon: Icons.merge_type,
                  loading: vm.loading,
                  onPressed: chosen.isEmpty ? null : () => _merge(vm),
                ),
              ),
            ),
      body: body,
    );
  }
}
