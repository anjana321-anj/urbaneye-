import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Feature F05 - Street Light (citizen form part)
/// US-31: the fault is picked from the sub-category chips; the pole ID
/// helps the Streetlight Admin dashboard (US-30).
class StreetlightFields extends StatelessWidget {
  const StreetlightFields({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ReportViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          "Pole ID",
          subtitle: "Optional - printed on the pole, e.g. KMC-10-0231",
        ),
        AppTextField(
          label: "Pole ID",
          initialValue: vm.draft?.poleId ?? "",
          prefixIcon: Icons.lightbulb_outline,
          onChanged: vm.setPoleId,
        ),
      ],
    );
  }
}
