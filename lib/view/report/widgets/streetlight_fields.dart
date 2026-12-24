import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/pole/pole_scanner_screen.dart';
import 'package:urban_eye/viewmodel/pole_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// Feature F05 - Street Light (citizen form part)
/// US-31: the fault is picked from the sub-category chips; the pole ID
/// helps the Streetlight Admin dashboard (US-30).
/// Sprint 6 - US-32: scan the QR code on the pole (fills the pole ID and
/// location) or type the ID if the QR is damaged; invalid IDs show an error.
class StreetlightFields extends StatefulWidget {
  const StreetlightFields({super.key});

  @override
  State<StreetlightFields> createState() => _StreetlightFieldsState();
}

class _StreetlightFieldsState extends State<StreetlightFields> {
  late TextEditingController poleController;

  @override
  void initState() {
    super.initState();
    poleController = TextEditingController(
      text: context.read<ReportViewModel>().draft?.poleId ?? "",
    );
  }

  @override
  void dispose() {
    poleController.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final raw = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const PoleScannerScreen()),
    );
    if (raw == null || !mounted) return;
    await _check(raw, fromQr: true);
  }

  Future<void> _check(String value, {bool fromQr = false}) async {
    FocusScope.of(context).unfocus();
    final poleVm = context.read<PoleViewModel>();
    final reportVm = context.read<ReportViewModel>();
    final pole = await poleVm.lookup(value, fromQr: fromQr);
    if (!mounted) return;
    if (pole == null) {
      Fluttertoast.showToast(msg: tr(poleVm.error ?? "Invalid pole ID"));
      return;
    }
    reportVm.applyPole(pole);
    poleController.text = pole.poleId;
    Fluttertoast.showToast(msg: tr("Pole found - ID and location filled"));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final poleVm = context.watch<PoleViewModel>();
    final verified = vm.draft?.poleVerified ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          "Pole ID",
          subtitle: "Scan the QR code on the pole or type the ID, e.g. KMC-10-0231",
        ),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: poleVm.loading ? null : _scan,
            icon: const Icon(Icons.qr_code_scanner),
            label: const TText("Scan pole QR code"),
          ),
        ),
        const SizedBox(height: 10),
        AppTextField(
          controller: poleController,
          label: "Pole ID",
          prefixIcon: Icons.lightbulb_outline,
          onChanged: (value) => vm.setPoleId(value),
          suffix: poleVm.loading
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : TextButton(
                  onPressed: () => _check(poleController.text),
                  child: const TText("Check"),
                ),
        ),
        if (verified)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Icon(Icons.verified, color: AppColors.success, size: 18),
                SizedBox(width: 6),
                TText(
                  "Pole verified - location set from the pole",
                  style: TextStyle(color: AppColors.success, fontSize: 12.5),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
