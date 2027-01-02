import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Number + label in the department stats card (US-70).
class StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const StatCell({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color),
          ),
          TText(label, style: const TextStyle(fontSize: 11.5, color: AppColors.textGrey)),
        ],
      ),
    );
  }
}
