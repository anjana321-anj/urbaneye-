import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-15.2: reject with a reason (quick reasons or free text).
Future<String?> askRejectReason(BuildContext context) {
  return showDialog<String>(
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
      title: const Text("Reject report"),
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
                    label: Text(reason),
                    onPressed: () => reasonController.text = reason,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: "Reason (shown to citizen)"),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
        TextButton(
          onPressed: () => Navigator.pop(context, reasonController.text),
          child: const Text("Reject", style: TextStyle(color: AppColors.danger)),
        ),
      ],
    );
  }
}
