import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-61.1: 1 to 5 stars. Read-only when [onChanged] is null.
class StarRatingBar extends StatelessWidget {
  final int value;
  final ValueChanged<int>? onChanged;
  final double size;

  const StarRatingBar({super.key, required this.value, this.onChanged, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int star = 1; star <= 5; star++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(star),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: size / 12),
              child: Icon(
                star <= value ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size,
                color: star <= value ? AppColors.warning : AppColors.textGrey,
              ),
            ),
          ),
      ],
    );
  }
}
