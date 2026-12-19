import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/report/create_report_screen.dart';
import 'package:urban_eye/view/report/widgets/withdraw_dialog.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-13: Edit and Withdraw, shown only while the status is "Submitted".
class EditWithdrawButtons extends StatelessWidget {
  final ReportModel report;

  const EditWithdrawButtons({super.key, required this.report});

  Future<void> _withdraw(BuildContext context, ReportViewModel vm) async {
    final user = context.read<UserViewModel>().currentUser;
    if (user == null) return;
    final sure = await confirmWithdraw(context);
    if (!sure) return;
    final ok = await vm.withdraw(report, user);
    Fluttertoast.showToast(msg: tr(ok ? "Report withdrawn" : (vm.error ?? "Could not withdraw")));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () {
              vm.startEdit(report);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CreateReportScreen()),
              );
            },
            icon: const Icon(Icons.edit_outlined),
            label: const TText("Edit"),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.danger,
              side: const BorderSide(color: AppColors.danger),
            ),
            onPressed: vm.loading ? null : () => _withdraw(context, vm),
            icon: const Icon(Icons.undo),
            label: const TText("Withdraw"),
          ),
        ),
      ],
    );
  }
}
