import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// US-60 rules in plain words.
class HowToEarnCard extends StatelessWidget {
  const HowToEarnCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TText("How to earn points", style: TextStyle(fontWeight: FontWeight.w800)),
            SizedBox(height: 8),
            TText("+10 when your report is verified"),
            TText("+5 more when it is resolved"),
            TText("Badges at 50, 200 and 500 points"),
            SizedBox(height: 4),
            TText(
              "Rejected or fake reports earn no points.",
              style: TextStyle(color: AppColors.danger),
            ),
          ],
        ),
      ),
    );
  }
}
