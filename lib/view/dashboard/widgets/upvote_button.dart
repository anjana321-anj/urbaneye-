import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/viewmodel/feed_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-58: "I face this too" - one upvote per user per report.
/// [large] = full-width button for the detail screen.
class UpvoteButton extends StatelessWidget {
  final ReportModel report;
  final bool large;

  const UpvoteButton({super.key, required this.report, this.large = false});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FeedViewModel>();
    final user = context.watch<UserViewModel>().currentUser;
    final done = user != null && report.upvoterIds.contains(user.id);
    final mine = user != null && report.reporterIds.contains(user.id);
    final busy = vm.isUpvoting(report.id);
    final color = done ? AppColors.primary : AppColors.textGrey;

    Future<void> upvote() async {
      if (user == null) return;
      if (mine) {
        Fluttertoast.showToast(msg: tr("This is your report"));
        return;
      }
      if (done) {
        Fluttertoast.showToast(msg: tr("You already said you face this"));
        return;
      }
      final ok = await vm.upvote(report.id, user.id);
      if (!ok) Fluttertoast.showToast(msg: tr(vm.error ?? "Could not upvote"));
    }

    if (large) {
      return OutlinedButton.icon(
        onPressed: busy ? null : upvote,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          minimumSize: const Size.fromHeight(46),
        ),
        icon: Icon(done ? Icons.thumb_up : Icons.thumb_up_outlined),
        label: Text("${tr("I face this too")} · ${report.upvotes}"),
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: busy ? null : upvote,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(done ? Icons.thumb_up : Icons.thumb_up_outlined, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              "${report.upvotes}",
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
