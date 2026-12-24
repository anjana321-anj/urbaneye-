import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_constants.dart';

/// Ward picker 1..32 (Kathmandu Metropolitan City).
class WardDropdown extends StatelessWidget {
  final int? value;
  final ValueChanged<int?> onChanged;
  final bool allowAll;
  final String label;

  const WardDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.allowAll = false,
    this.label = "Ward number",
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int?>(
      // ignore: deprecated_member_use
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: tr(label),
        prefixIcon: const Icon(Icons.location_city_outlined),
      ),
      items: [
        if (allowAll)
          const DropdownMenuItem<int?>(value: null, child: TText("All wards")),
        for (int w = 1; w <= AppRules.totalWards; w++)
          DropdownMenuItem<int?>(value: w, child: Text("${tr("Ward")} $w")),
      ],
      onChanged: onChanged,
    );
  }
}
