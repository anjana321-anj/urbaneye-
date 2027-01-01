import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/net_image.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/rating/widgets/star_rating_bar.dart';
import 'package:urban_eye/viewmodel/rating_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-61 Rate resolution quality
/// 1 to 5 stars with an optional comment, within 7 days of resolution.
/// The average is shown on the department dashboard.
class RateResolutionScreen extends StatefulWidget {
  final ReportModel report;

  const RateResolutionScreen({super.key, required this.report});

  @override
  State<RateResolutionScreen> createState() => _RateResolutionScreenState();
}

class _RateResolutionScreenState extends State<RateResolutionScreen> {
  final TextEditingController commentController = TextEditingController();

  static const List<String> _labels = [
    "Tap a star",
    "Very poor",
    "Poor",
    "Okay",
    "Good",
    "Excellent",
  ];

  @override
  void initState() {
    super.initState();
    context.read<RatingViewModel>().reset();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> _submit(RatingViewModel vm) async {
    final user = context.read<UserViewModel>().currentUser;
    if (user == null) return;
    final ok = await vm.submit(widget.report, commentController.text, user);
    if (!mounted) return;
    Fluttertoast.showToast(
      msg: ok ? tr("Thank you for your feedback!") : tr(vm.error ?? "Failed"),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RatingViewModel>();
    final report = widget.report;

    return Scaffold(
      appBar: AppBar(title: const TText("Rate the work")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (report.afterPhotoUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(height: 180, child: NetImage(report.afterPhotoUrl!)),
            ),
          const SizedBox(height: 12),
          Text(
            "${report.trackingId} · ${tr(report.subCategory)}",
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textGrey),
          ),
          const SizedBox(height: 16),
          const TText(
            "How happy are you with how this was fixed?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Center(child: StarRatingBar(value: vm.stars, onChanged: vm.setStars, size: 44)),
          const SizedBox(height: 6),
          TText(
            _labels[vm.stars],
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: commentController,
            label: "Comment",
            hint: "Optional - what was good or what could be better",
            maxLines: 3,
            maxLength: 300,
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: "Submit rating",
            icon: Icons.send,
            loading: vm.loading,
            onPressed: () => _submit(vm),
          ),
        ],
      ),
    );
  }
}
