import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Feature F03 - Illegal Parking (citizen form part)
/// US-16 Number plate read automatically (OCR) into an editable field
/// US-17 Violation type (one must be selected)
class ParkingFields extends StatefulWidget {
  const ParkingFields({super.key});

  @override
  State<ParkingFields> createState() => _ParkingFieldsState();
}

class _ParkingFieldsState extends State<ParkingFields> {
  final TextEditingController plateController = TextEditingController();

  @override
  void dispose() {
    plateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;

    // keep the text field in sync when OCR fills the plate
    if (plateController.text != draft.plateNumber) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && plateController.text != draft.plateNumber) {
          plateController.text = draft.plateNumber;
        }
      });
    }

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
                label: Text(type),
                selected: draft.violationType == type,
                onSelected: (_) => vm.setViolationType(type),
              ),
          ],
        ),
        const SectionTitle("Number plate",
            subtitle: "Read automatically from your photo - you can correct it"),
        AppTextField(
          controller: plateController,
          label: "Plate number",
          hint: "e.g. बा २ प ४५६७ or BA 2 PA 4567",
          prefix: const Icon(Icons.directions_car_outlined),
          onChanged: vm.setPlateNumber,
          suffix: vm.ocrLoading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : (draft.photos.isNotEmpty
                  ? IconButton(
                      tooltip: "Read again",
                      icon: const Icon(Icons.document_scanner_outlined),
                      onPressed: () => vm.readPlate(draft.photos.first),
                    )
                  : null),
        ),
        if (vm.plateNotFound)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              "No plate found in the photo. Please type the number.",
              style: TextStyle(color: AppColors.warning, fontSize: 12.5),
            ),
          ),
      ],
    );
  }
}
