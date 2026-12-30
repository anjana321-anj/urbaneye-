import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/report/widgets/reopen_photo_box.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 5 - US-62 Reopen issue if not satisfied
///  - available within 7 days of resolution
///  - reason and a new photo are required
///  - report returns to "In Progress" and the admin is notified
class ReopenReportScreen extends StatefulWidget {
  final ReportModel report;

  const ReopenReportScreen({super.key, required this.report});

  @override
  State<ReopenReportScreen> createState() => _ReopenReportScreenState();
}

class _ReopenReportScreenState extends State<ReopenReportScreen> {
  final TextEditingController reasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ReportViewModel>().clearReopen(),
    );
  }

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  Future<void> _reopen(ReportViewModel vm) async {
    final user = context.read<UserViewModel>().currentUser;
    if (user == null) return;
    final ok = await vm.reopen(widget.report, reasonController.text, user);
    if (!mounted) return;
    if (ok) {
      Fluttertoast.showToast(msg: tr("Report reopened. The department has been notified."));
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not reopen"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text("${tr("Reopen")} ${widget.report.trackingId}")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.warning),
                SizedBox(width: 10),
                Expanded(
                  child: TText(
                    "Not really fixed? Tell us what is wrong and add a new photo. The report goes back to 'In Progress'.",
                  ),
                ),
              ],
            ),
          ),
          const SectionTitle("Reason", subtitle: "Required"),
          AppTextField(
            controller: reasonController,
            label: "What is still wrong?",
            maxLines: 4,
            maxLength: 300,
          ),
          const SectionTitle("New photo", subtitle: "Required"),
          ReopenPhotoBox(photo: vm.reopenPhoto, onTap: vm.pickReopenPhoto),
          const SizedBox(height: 24),
          PrimaryButton(
            label: "Reopen report",
            icon: Icons.replay,
            color: AppColors.warning,
            loading: vm.loading,
            onPressed: () => _reopen(vm),
          ),
        ],
      ),
    );
  }
}
