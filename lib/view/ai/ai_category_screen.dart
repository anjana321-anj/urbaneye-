import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/ai/widgets/ai_analyzing_card.dart';
import 'package:urban_eye/view/ai/widgets/ai_category_result.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/report/create_report_screen.dart';
import 'package:urban_eye/viewmodel/ai_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Sprint 7 - US-53 AI auto-categorization
///  1. the AI suggests one of the six categories after the photo is added
///  2. the suggestion appears within 5 seconds (on-device, works offline)
///  3. the user accepts it or picks another category
/// The photo becomes the first photo of the report.
class AiCategoryScreen extends StatefulWidget {
  const AiCategoryScreen({super.key});

  @override
  State<AiCategoryScreen> createState() => _AiCategoryScreenState();
}

class _AiCategoryScreenState extends State<AiCategoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AiViewModel>().resetCategory();
  }

  void _continue(AiViewModel ai, String category) {
    final reportVm = context.read<ReportViewModel>();
    reportVm.startDraft(category);
    if (ai.photo != null) reportVm.attachPhoto(ai.photo!);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const CreateReportScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Report with a photo")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 230,
              color: AppColors.skyLight,
              child: ai.photo == null
                  ? const Center(
                      child: Icon(Icons.add_a_photo_outlined, size: 56, color: AppColors.primary),
                    )
                  : Image.file(ai.photo!, fit: BoxFit.cover, width: double.infinity),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: ai.analyzing ? null : () => ai.pickAndSuggest(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const TText("Camera"),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: ai.analyzing ? null : () => ai.pickAndSuggest(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const TText("Gallery"),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (ai.analyzing)
            const AiAnalyzingCard()
          else if (ai.categorySuggestion != null)
            AiCategoryResult(
              suggestion: ai.categorySuggestion!,
              onChoose: (category) => _continue(ai, category),
            )
          else
            const TText(
              "Take a photo of the problem. The AI suggests the category in a few seconds and you can change it.",
              style: TextStyle(color: AppColors.textGrey),
            ),
        ],
      ),
    );
  }
}
