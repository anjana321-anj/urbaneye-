import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/pill.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/report/report_detail_screen.dart';
import 'package:urban_eye/view/report/widgets/tracking_id_box.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-11.2: the tracking ID is shown on the success screen.
class ReportSuccessScreen extends StatelessWidget {
  const ReportSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final report = context.watch<ReportViewModel>().lastSubmitted;
    if (report == null) return const Scaffold();
    final category = Categories.byKey(report.category);
    final adminName =
        report.assignedAdminName != null ? " (${report.assignedAdminName})" : "";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: AppColors.success, size: 72),
              ),
              const SizedBox(height: 20),
              const TText(
                "Report submitted",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                "${tr("It was sent to the")} ${category.adminTitle}$adminName. ${tr("You will get a notification at every status change.")}",
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textGrey, height: 1.4),
              ),
              const SizedBox(height: 24),
              TrackingIdBox(trackingId: report.trackingId),
              if (report.isUrgent) ...[
                const SizedBox(height: 14),
                const Pill(
                  "Marked URGENT - the admin was alerted immediately",
                  color: AppColors.danger,
                  icon: Icons.priority_high,
                ),
              ],
              const Spacer(),
              PrimaryButton(
                label: "View status",
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportDetailScreen(reportId: report.id),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const TText("Back to home"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
