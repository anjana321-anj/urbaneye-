import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// US-16: plate number filled by on-device OCR (Devanagari + English),
/// always editable; if no plate is found the user is asked to type it.
class PlateNumberField extends StatefulWidget {
  const PlateNumberField({super.key});

  @override
  State<PlateNumberField> createState() => _PlateNumberFieldState();
}

class _PlateNumberFieldState extends State<PlateNumberField> {
  final TextEditingController plateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    plateController.text = context.read<ReportViewModel>().draft?.plateNumber ?? "";
  }

  @override
  void dispose() {
    plateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft!;

    // keep the field in sync when OCR fills the plate
    if (plateController.text != draft.plateNumber) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && plateController.text != draft.plateNumber) {
          plateController.text = draft.plateNumber;
        }
      });
    }

    Widget? suffix;
    if (vm.ocrLoading) {
      suffix = const Padding(
        padding: EdgeInsets.all(14),
        child: SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    } else if (draft.photos.isNotEmpty) {
      suffix = IconButton(
        tooltip: "Read again",
        icon: const Icon(Icons.document_scanner_outlined),
        onPressed: () => vm.readPlate(draft.photos.first),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: plateController,
          label: "Plate number",
          hint: "e.g. बा २ प ४५६७ or BA 2 PA 4567",
          prefixIcon: Icons.directions_car_outlined,
          onChanged: vm.setPlateNumber,
          suffix: suffix,
        ),
        if (vm.plateNotFound)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: TText(
              "No plate found in the photo. Please type the number.",
              style: TextStyle(color: AppColors.warning, fontSize: 12.5),
            ),
          ),
      ],
    );
  }
}
