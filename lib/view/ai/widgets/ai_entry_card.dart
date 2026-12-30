import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/ai/ai_category_screen.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// US-53 entry on the "What do you want to report?" screen.
class AiEntryCard extends StatelessWidget {
  const AiEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.primary,
      child: ListTile(
        leading: const Icon(Icons.auto_awesome, color: Colors.white, size: 30),
        title: const TText(
          "Not sure? Take a photo",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        subtitle: const TText(
          "AI suggests the category for you",
          style: TextStyle(color: Colors.white70),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.white),
        onTap: () => Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const AiCategoryScreen()),
        ),
      ),
    );
  }
}
