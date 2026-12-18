import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/report/widgets/plate_number_field.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Feature F03 - Illegal Parking (citizen form part)
/// US-17 violation type (one must be selected)
/// US-16 number plate read by OCR (see PlateNumberField)
class ParkingFields extends StatelessWidget {
  const ParkingFields({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle("Type of violation", subtitle: "Required"),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in Categories.violationTypes)
              ChoiceChip(
                label: Text(tr(type)),
                selected: draft.violationType == type,
                onSelected: (_) => vm.setViolationType(type),
              ),
          ],
        ),
        const SectionTitle(
          "Number plate",
          subtitle: "Read automatically from your photo - you can correct it",
        ),
        const PlateNumberField(),
      ],
    );
  }
}
