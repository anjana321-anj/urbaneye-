import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';

/// Seven shimmering weekday rows while the schedule loads.
class ScheduleShimmer extends StatelessWidget {
  const ScheduleShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < 7; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: ShimmerBox(height: 56, radius: 14),
          ),
      ],
    );
  }
}
