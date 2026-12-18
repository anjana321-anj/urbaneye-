import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/report/widgets/reopen_photo_box.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

class ReopenReportScreen extends StatefulWidget {
  final ReportModel report;
  const ReopenReportScreen({super.key, required this.report});

  @override
  State<ReopenReportScreen> createState() => _ReopenReportScreenState();
}

class _ReopenReportScreenState extends State<ReopenReportScreen> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit(ReportViewModel vm, UserModel user) async {
    final success = await vm.reopen(widget.report, _reasonController.text, user);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Report reopened successfully.")),
      );
      Navigator.pop(context);
    } else if (vm.error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final user = UserModel(id: 'current_user', name: 'Citizen', email: 'citizen@example.com', role: 'citizen');

    return Scaffold(
      appBar: AppBar(title: Text("Reopen ${widget.report.trackingId}")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Provide reason and a new photo showing the issue persists:", style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: "Reason for reopening",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ReopenPhotoBox(
              photo: vm.reopenPhoto,
              onTap: vm.pickReopenPhoto,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: vm.loading ? null : () => _submit(vm, user),
              child: vm.loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Submit Reopen Request"),
            ),
          ],
        ),
      ),
    );
  }
}
