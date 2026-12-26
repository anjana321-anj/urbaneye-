import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-13.3: confirm before withdrawing. Returns true when confirmed.
Future<bool> confirmWithdraw(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const TText("Withdraw report?"),
      content: const TText(
        "The report will be marked 'Withdrawn' and removed from the public feed. This cannot be undone.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const TText("Cancel"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const TText("Withdraw", style: TextStyle(color: AppColors.danger)),
        ),
      ],
    ),
  );
  return result ?? false;
}
