import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-11.3: any user can search a report by its tracking ID.
class TrackReportScreen extends StatefulWidget {
  const TrackReportScreen({super.key});

  @override
  State<TrackReportScreen> createState() => _TrackReportScreenState();
}

class _TrackReportScreenState extends State<TrackReportScreen> {
  TextEditingController idController = TextEditingController();

  @override
  void dispose() {
    idController.dispose();
    super.dispose();
  }

  Future<void> _search(ReportViewModel vm) async {
    if (idController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: tr("Enter a tracking ID"));
      return;
    }
    final report = await vm.searchByTrackingId(idController.text);
    if (!mounted) return;
    if (report == null) {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Not found"));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ReportDetailScreen(reportId: report.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Track a report")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TText(
              "Enter the tracking ID you received after submitting, for example UE-ROD-2026-00042.",
              style: TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: idController,
              label: "Tracking ID",
              hint: "UE-XXX-2026-00000",
              prefixIcon: Icons.qr_code_2,
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: "Search",
              icon: Icons.search,
              loading: vm.loading,
              onPressed: () => _search(vm),
            ),
          ],
        ),
      ),
    );
  }
}
