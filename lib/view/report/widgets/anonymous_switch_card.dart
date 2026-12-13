import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-09: post anonymously - public sees "Anonymous Citizen".
class AnonymousSwitchCard extends StatelessWidget {
  const AnonymousSwitchCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final anonymous = vm.draft?.isAnonymous ?? false;

    return Card(
      child: SwitchListTile(
        value: anonymous,
        onChanged: vm.setAnonymous,
        title: const Text("Post anonymously"),
        subtitle: const Text(
          "The public sees 'Anonymous Citizen'. The department can still contact you for follow-up.",
          style: TextStyle(fontSize: 12.5),
        ),
        secondary: Icon(
          anonymous ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
