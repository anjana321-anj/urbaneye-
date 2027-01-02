import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/account_review/widgets/blocked_banner.dart';
import 'package:urban_eye/view/ai/widgets/ai_entry_card.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/permit/permit_lookup_screen.dart';
import 'package:urban_eye/view/report/create_report_screen.dart';
import 'package:urban_eye/view/report/widgets/category_tile.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-08: the six categories; choosing one is required.
/// Sprint 6 - US-51: "Check a building permit" before reporting construction.
/// Sprint 7 - US-53: "Not sure? Take a photo" - AI suggests the category.
class SelectCategoryScreen extends StatelessWidget {
  const SelectCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TText("What do you want to report?")),
      body: CustomScrollView(
        slivers: [
          // US-04 blocked accounts see why; US-53 let the AI choose (Sprint 7)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(children: [BlockedBanner(), AiEntryCard()]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.05,
              ),
              itemCount: Categories.all.length,
              itemBuilder: (context, index) {
                final category = Categories.all[index];
                return CategoryTile(
                  category: category,
                  onTap: () {
                    context.read<ReportViewModel>().startDraft(category.key);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const CreateReportScreen()),
                    );
                  },
                );
              },
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverToBoxAdapter(
              child: Card(
                child: ListTile(
                  leading: const Icon(Icons.apartment_outlined, color: AppColors.purple),
                  title: const TText("Check a building permit"),
                  subtitle: const TText(
                    "Is this construction legal? Search by permit, house or ward.",
                    style: TextStyle(fontSize: 12.5),
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const PermitLookupScreen()),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
