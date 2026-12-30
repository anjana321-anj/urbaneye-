import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/report_card_shimmer.dart';

/// A list of report card shimmers (feed, my reports, dashboards).
class ReportListShimmer extends StatelessWidget {
  final int count;
  final bool scrollable;

  const ReportListShimmer({super.key, this.count = 5, this.scrollable = true});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: scrollable ? const EdgeInsets.all(16) : EdgeInsets.zero,
      shrinkWrap: !scrollable,
      physics: scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      itemCount: count,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) => const ReportCardShimmer(),
    );
  }
}
