import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/viewmodel/rating_view_model.dart';

class RateResolutionScreen extends StatefulWidget {
  final ReportModel report;
  final UserModel user;

  const RateResolutionScreen({super.key, required this.report, required this.user});

  @override
  State<RateResolutionScreen> createState() => _RateResolutionScreenState();
}

class _RateResolutionScreenState extends State<RateResolutionScreen> {
  int _rating = 5;
  final TextEditingController _feedbackController = TextEditingController();

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RatingViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text("Rate Resolution Quality")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Rate resolution for ${widget.report.trackingId}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(
                  icon: Icon(star <= _rating ? Icons.star : Icons.star_border, color: Colors.amber, size: 36),
                  onPressed: () => setState(() => _rating = star),
                );
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _feedbackController,
              decoration: const InputDecoration(
                labelText: "Comments / Feedback",
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
            ),
            if (vm.error != null) ...[
              const SizedBox(height: 8),
              Text(vm.error!, style: const TextStyle(color: Colors.red)),
            ],
            const Spacer(),
            ElevatedButton(
              onPressed: vm.loading
                  ? null
                  : () async {
                      final ok = await vm.submitRating(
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
                  ? const CircularProgressIndicator()
                  : const Text("Submit Rating"),
            ),
          ],
        ),
      ),
    );
  }
}
