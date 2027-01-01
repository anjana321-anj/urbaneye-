import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/ai/widgets/ai_entry_card.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/report/create_report_screen.dart';
import 'package:urban_eye/view/report/widgets/category_tile.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

class SelectCategoryScreen extends StatelessWidget {
  const SelectCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const TText("What do you want to report?")),
      body: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(children: [AiEntryCard()]),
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
        ],
      ),
    );
  }
}