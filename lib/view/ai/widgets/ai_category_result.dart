import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/ai_suggestion.dart';
import 'package:urban_eye/view/ai/widgets/confidence_bar.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// US-53.3: the suggested category; the user accepts it or picks another.
class AiCategoryResult extends StatelessWidget {
  final AiSuggestion suggestion;
  final ValueChanged<String> onChoose;

  const AiCategoryResult({super.key, required this.suggestion, required this.onChoose});

  @override
  Widget build(BuildContext context) {
    final key = suggestion.category;
    final category = key == null ? null : Categories.byKey(key);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (category != null)
          Card(
            color: category.color.withValues(alpha: 0.08),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TText("AI suggestion", style: TextStyle(color: AppColors.textGrey)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(category.icon, color: category.color, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          category.name,
                          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ConfidenceBar(confidence: suggestion.confidence),
                  const SizedBox(height: 6),
                  Text(
                    "${tr("Took")} ${(suggestion.took.inMilliseconds / 1000).toStringAsFixed(1)} s"
                    "${suggestion.fromTrainedModel ? '' : ' · ${tr("basic model - please check")}'}",
                    style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: "Use this category",
                    icon: Icons.check,
                    onPressed: () => onChoose(category.key),
                  ),
                ],
              ),
            ),
          )
        else
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: TText("AI could not tell the category from this photo. Please choose it below."),
            ),
          ),
        const SizedBox(height: 12),
        TText(
          category == null ? "Choose the category" : "Not right? Choose another category",
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in Categories.all)
              if (c.key != key)
                ActionChip(
                  avatar: Icon(c.icon, color: c.color, size: 18),
                  label: Text(c.name),
                  onPressed: () => onChoose(c.key),
                ),
          ],
        ),
      ],
    );
  }
}
