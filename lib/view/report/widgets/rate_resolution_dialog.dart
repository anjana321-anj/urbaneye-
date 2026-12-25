import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

class RateResolutionDialog extends StatefulWidget {
  final ReportModel report;
  final UserModel user;

  const RateResolutionDialog({super.key, required this.report, required this.user});

  @override
  State<RateResolutionDialog> createState() => _RateResolutionDialogState();
}

class _RateResolutionDialogState extends State<RateResolutionDialog> {
  int _rating = 5;
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();

    return AlertDialog(
      title: const Text("Rate Resolution Quality"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("How satisfied are you with the resolution of this issue?"),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(
                  icon: Icon(
                    star <= _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                  onPressed: () => setState(() => _rating = star),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _feedbackController,
              decoration: const InputDecoration(
                labelText: "Feedback (Optional)",
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            if (vm.error != null) ...[
              const SizedBox(height: 8),
              Text(vm.error!, style: const TextStyle(color: Colors.red)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: vm.loading
              ? null
              : () async {
                  final ok = await vm.rateResolution(
                    widget.report,
                    _rating,
                    _feedbackController.text,
                    widget.user,
                  );
                  if (ok && mounted) {
                    Navigator.pop(context, true);
                  }
                },
          child: vm.loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text("Submit Rating"),
        ),
      ],
    );
  }
}
