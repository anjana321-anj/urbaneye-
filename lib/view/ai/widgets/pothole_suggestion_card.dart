import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/ai/widgets/ai_analyzing_card.dart';
import 'package:urban_eye/view/ai/widgets/confidence_bar.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/ai_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-38 AI pothole detection on the road report form.
///  1. suggests sub-category and severity from the first photo
///  2. shown within 5 seconds
///  3. the user accepts it, or changes the chips below
class PotholeSuggestionCard extends StatefulWidget {
  const PotholeSuggestionCard({super.key});

  @override
  State<PotholeSuggestionCard> createState() => _PotholeSuggestionCardState();
}

class _PotholeSuggestionCardState extends State<PotholeSuggestionCard> {
  @override
  void initState() {
    super.initState();
    context.read<AiViewModel>().resetPothole();
  }

  @override
  Widget build(BuildContext context) {
    final reportVm = context.watch<ReportViewModel>();
    final ai = context.watch<AiViewModel>();
    final photos = reportVm.draft?.photos ?? [];

    if (photos.isEmpty) return const SizedBox.shrink();
    // start the detection for the first photo (once per photo)
    WidgetsBinding.instance.addPostFrameCallback((_) => ai.detectPothole(photos.first));

    if (ai.potholeAnalyzing) return const AiAnalyzingCard();
    final s = ai.potholeSuggestion;
    if (s == null) return const SizedBox.shrink();

    if (!s.hasResult) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.auto_awesome, color: AppColors.textGrey),
          title: TText("AI found no pothole. Choose the damage type yourself."),
        ),
      );
    }

    return Card(
      color: AppColors.skyLight,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "${tr("AI detected")}: ${tr(s.subCategory!)}"
                    "${s.severity == null ? '' : ' · ${tr(s.severity!)}'}",
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ConfidenceBar(confidence: s.confidence),
            if (!s.fromTrainedModel)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: TText(
                  "Basic model - please check the severity yourself",
                  style: TextStyle(fontSize: 12, color: AppColors.textGrey),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: () {
                    reportVm.applyRoadSuggestion(s.subCategory, s.severity);
                    ai.dismissPothole();
                  },
                  icon: const Icon(Icons.check),
                  label: Text(tr("Accept")),
                ),
                const SizedBox(width: 8),
                TextButton(onPressed: ai.dismissPothole, child: Text(tr("Change myself"))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
