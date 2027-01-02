import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// What the admin chose in the reject dialog.
class RejectDecision {
  final String reason;
  final bool fake; // US-04.2 counts towards flagging the account

  const RejectDecision(this.reason, this.fake);
}

/// US-15.2: reject with a reason (quick reasons or free text).
/// Sprint 7 - US-04.2: "Fake / spam report" also counts against the account.
Future<RejectDecision?> askRejectReason(BuildContext context) {
  return showDialog<RejectDecision>(
    context: context,
    builder: (context) => const RejectReasonDialog(),
  );
}

class RejectReasonDialog extends StatefulWidget {
  const RejectReasonDialog({super.key});

  @override
  State<RejectReasonDialog> createState() => _RejectReasonDialogState();
}

class _RejectReasonDialogState extends State<RejectReasonDialog> {
  final TextEditingController reasonController = TextEditingController();
  bool fake = false;

  static const List<String> quickReasons = [
    "Fake or irrelevant photo",
    "Duplicate report",
    "Outside municipality",
    "Not a municipal issue",
  ];

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const TText("Reject report"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final reason in quickReasons)
                  ActionChip(
                    label: Text(tr(reason)),
                    onPressed: () => setState(() {
                      reasonController.text = tr(reason);
                      if (reason == quickReasons.first) fake = true;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: InputDecoration(labelText: tr("Reason (shown to citizen)")),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: fake,
              onChanged: (value) => setState(() => fake = value ?? false),
              title: const TText("Fake / spam report"),
              subtitle: const TText(
                "3 fake reports flag the account for the Super Admin",
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const TText("Cancel")),
        TextButton(
          onPressed: () => Navigator.pop(context, RejectDecision(reasonController.text, fake)),
          child: const TText("Reject", style: TextStyle(color: AppColors.danger)),
        ),
      ],
    );
  }
}
