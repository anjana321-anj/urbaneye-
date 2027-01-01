import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/viewmodel/feed_view_model.dart';

/// Horizontal chips to filter the feed by category quickly (US-14.3).
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FeedViewModel>();

    void select(String? category) =>
        vm.setFilters(category: category, ward: vm.ward, status: vm.status);

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const TText("All"),
              selected: vm.category == null,
              onSelected: (_) => select(null),
            ),
          ),
          for (final c in Categories.all)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(c.icon, size: 16, color: c.color),
                label: Text(c.name),
                selected: vm.category == c.key,
                onSelected: (_) => select(c.key),
              ),
            ),
        ],
      ),
    );
  }
}
