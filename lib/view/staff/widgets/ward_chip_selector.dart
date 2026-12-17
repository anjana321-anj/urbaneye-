import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';

/// US-66: choose the wards an admin / worker covers (none = all wards).
class WardChipSelector extends StatelessWidget {
  final Set<int> selected;
  final ValueChanged<int> onToggle;
  final VoidCallback onClear;
  final String title;
  final String emptyHint;

  const WardChipSelector({
    super.key,
    required this.selected,
    required this.onToggle,
    required this.onClear,
    this.title = "Wards",
    this.emptyHint = "None selected = all wards",
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title,
          subtitle: selected.isEmpty
              ? emptyHint
              : "${selected.length} ${tr("ward(s) selected")}",
          trailing: selected.isEmpty
              ? null
              : TextButton(onPressed: onClear, child: const TText("All wards")),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (int w = 1; w <= AppRules.totalWards; w++)
              FilterChip(
                label: Text("$w"),
                selected: selected.contains(w),
                onSelected: (_) => onToggle(w),
              ),
          ],
        ),
      ],
    );
  }
}
