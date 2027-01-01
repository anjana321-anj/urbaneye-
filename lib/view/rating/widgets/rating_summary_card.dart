import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/rating/widgets/star_rating_bar.dart';

/// US-61.3: average citizen rating on the department dashboard.
class RatingSummaryCard extends StatelessWidget {
  final double? average;
  final int count;

  const RatingSummaryCard({super.key, required this.average, required this.count});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.star_rate_rounded, color: AppColors.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                average == null
                    ? tr("No citizen ratings yet")
                    : "${tr("Average rating")}: ${average!.toStringAsFixed(1)} / 5 ($count)",
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (average != null) StarRatingBar(value: average!.round(), size: 18),
          ],
        ),
      ),
    );
  }
}
