import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/report/report_success_screen.dart';
import 'package:urban_eye/view/report/widgets/location_section.dart';
import 'package:urban_eye/view/report/widgets/media_picker_section.dart';
import 'package:urban_eye/view/report/widgets/parking_fields.dart';
import 'package:urban_eye/view/report/widgets/severity_selector.dart';
import 'package:urban_eye/view/report/widgets/streetlight_fields.dart';
import 'package:urban_eye/view/report/widgets/sub_category_selector.dart';
import 'package:urban_eye/view/report/widgets/waste_type_selector.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';

/// One form for every category. The category decides which extra section
/// is shown, so each feature lives in its own widget file:
///   Parking  -> ParkingFields      (US-16, US-17)
///   Waste    -> WasteTypeSelector  (US-23, US-24)
///   Light    -> StreetlightFields  (US-31)
///   Road     -> SeveritySelector   (US-36, US-37)
///   Water    -> sub-categories     (US-42, US-43)
///   Construction -> sub-categories (US-48)
/// Used for new reports and for editing (US-13).
class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    final vm = context.read<ReportViewModel>();
    descriptionController =
        TextEditingController(text: vm.draft?.description ?? "");
    // US-06: fill the location automatically for a new report
    if (!vm.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => vm.detectLocation());
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit(ReportViewModel vm) async {
    FocusScope.of(context).unfocus();
    vm.setDescription(descriptionController.text);
    final user = context.read<AuthViewModel>().currentUser;
    if (user == null) return;

    final success = await vm.submit(user);
    if (!mounted) return;
    if (!success) {
      showToast(vm.error);
      return;
    }
    if (vm.isEditing) {
      showToast("Report updated - tracking ID unchanged");
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ReportSuccessScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft;
    if (draft == null) {
      return const Scaffold(body: Center(child: Text("No report started")));
    }
    final category = Categories.byKey(draft.category);

    return Scaffold(
      appBar: AppBar(
        title: Text(vm.isEditing
            ? "Edit ${vm.editing!.trackingId}"
            : "Report ${category.name}"),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const MediaPickerSection(),
          const SubCategorySelector(),

          // ---------- category specific sections ----------
          if (draft.category == Categories.parking) const ParkingFields(),
          if (draft.category == Categories.waste) const WasteTypeSelector(),
          if (draft.category == Categories.streetLight)
            const StreetlightFields(),
          if (draft.category == Categories.road) const SeveritySelector(),

          const LocationSection(),

          const SectionTitle("Description", subtitle: "Optional"),
          AppTextField(
            controller: descriptionController,
            label: "Describe the problem",
            hint: "What, since when, anything that helps the team",
            maxLines: 4,
            maxLength: 500,
          ),

          // ---------- US-09 anonymous ----------
          Card(
            child: SwitchListTile(
              value: draft.isAnonymous,
              onChanged: vm.setAnonymous,
              title: const Text("Post anonymously"),
              subtitle: const Text(
                "The public sees 'Anonymous Citizen'. The department can still contact you for follow-up.",
                style: TextStyle(fontSize: 12.5),
              ),
              secondary: Icon(
                draft.isAnonymous
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: vm.isEditing ? "Save changes" : "Submit report",
            icon: vm.isEditing ? Icons.save_outlined : Icons.send,
            loading: vm.loading,
            onPressed: () => _submit(vm),
          ),
          if (vm.loading && !vm.isEditing)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                "Uploading photos and stamping date, time and GPS...",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, fontSize: 12.5),
              ),
            ),
        ],
      ),
    );
  }
}
