import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';

/// Shimmer for report detail screens (photo, title, rows, timeline).
class DetailShimmer extends StatelessWidget {
  const DetailShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ShimmerBox(height: 220, radius: 14),
        const SizedBox(height: 16),
        const ShimmerBox(height: 14, width: 160),
        const SizedBox(height: 10),
        const ShimmerBox(height: 22, width: 220),
        const SizedBox(height: 14),
        for (int i = 0; i < 4; i++) ...[
          const ShimmerBox(height: 14),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 16),
        for (int i = 0; i < 5; i++) ...[
          const Row(
            children: [
              ShimmerBox(height: 22, width: 22, radius: 11),
              SizedBox(width: 10),
              Expanded(child: ShimmerBox(height: 14)),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
