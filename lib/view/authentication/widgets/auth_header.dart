import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/app_logo.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// Logo, title and subtitle at the top of every authentication screen.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showLogo;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLogo) ...[
          const Center(child: AppLogo(height: 140)),
          const SizedBox(height: 20),
        ],
        TText(
          title,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryDark,
          ),
        ),
        const SizedBox(height: 8),
        TText(
          subtitle,
          style: const TextStyle(color: AppColors.textGrey, height: 1.4),
        ),
        const SizedBox(height: 28),
      ],
    );
  }
}
