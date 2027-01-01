import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';

/// Shimmer for simple list rows (notifications, staff, schedules).
class ListTileShimmer extends StatelessWidget {
  final int count;
  final bool scrollable; // false when placed inside another list

  const ListTileShimmer({super.key, this.count = 6, this.scrollable = true});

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
      itemBuilder: (context, index) => const Row(
        children: [
          ShimmerBox(height: 44, width: 44, radius: 22),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 14, width: 160),
                SizedBox(height: 8),
                ShimmerBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
