import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Sprint 5 - US-50 Confidential whistleblower mode (construction only):
/// identity hidden from everyone including admins, not shown in the public
/// feed, and still trackable with the tracking ID.
class ConfidentialSwitchCard extends StatelessWidget {
  const ConfidentialSwitchCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final on = vm.draft?.isConfidential ?? false;

    return Card(
      color: on ? const Color(0xFFF5F3FF) : Colors.white,
      child: SwitchListTile(
        value: on,
        onChanged: vm.setConfidential,
        secondary: Icon(
          on ? Icons.shield : Icons.shield_outlined,
          color: AppColors.purple,
        ),
        title: const TText("Confidential whistleblower mode"),
        subtitle: const TText(
          "Your identity is hidden from everyone, even admins. The report is not shown in the public feed. Keep your tracking ID to follow it.",
          style: TextStyle(fontSize: 12.5),
        ),
      ),
    );
  }
}
