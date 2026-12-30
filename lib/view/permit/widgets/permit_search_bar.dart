import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/viewmodel/permit_view_model.dart';

/// US-51.1: search by permit number, house number or ward.
class PermitSearchBar extends StatelessWidget {
  final PermitSearchBy searchBy;
  final ValueChanged<PermitSearchBy> onSearchByChanged;
  final TextEditingController controller;
  final int? ward;
  final ValueChanged<int?> onWardChanged;
  final bool loading;
  final VoidCallback onSearch;

  const PermitSearchBar({
    super.key,
    required this.searchBy,
    required this.onSearchByChanged,
    required this.controller,
    required this.ward,
    required this.onWardChanged,
    required this.loading,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PermitSearchBy>(
          segments: [
            ButtonSegment(value: PermitSearchBy.permitNumber, label: Text(tr("Permit no."))),
            ButtonSegment(value: PermitSearchBy.houseNumber, label: Text(tr("House no."))),
            ButtonSegment(value: PermitSearchBy.ward, label: Text(tr("Ward"))),
          ],
          selected: {searchBy},
          onSelectionChanged: (value) => onSearchByChanged(value.first),
        ),
        const SizedBox(height: 12),
        if (searchBy == PermitSearchBy.ward)
          WardDropdown(value: ward, onChanged: onWardChanged)
        else
          AppTextField(
            controller: controller,
            label: searchBy == PermitSearchBy.permitNumber ? "Permit number" : "House number",
            hint: searchBy == PermitSearchBy.permitNumber ? "e.g. KMC-2081-0456" : "e.g. 245/12",
            prefixIcon: Icons.search,
          ),
        const SizedBox(height: 12),
        PrimaryButton(label: "Check permit", icon: Icons.search, loading: loading, onPressed: onSearch),
      ],
    );
  }
}
