import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/services/connectivity_service.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/ai/widgets/pothole_suggestion_card.dart';
import 'package:urban_eye/view/offline/widgets/offline_banner.dart';
import 'package:urban_eye/view/report/report_success_screen.dart';
import 'package:urban_eye/view/report/widgets/anonymous_switch_card.dart';
import 'package:urban_eye/view/report/widgets/location_section.dart';
import 'package:urban_eye/view/report/widgets/media_picker_section.dart';
import 'package:urban_eye/view/report/widgets/severity_selector.dart';
import 'package:urban_eye/view/report/widgets/sub_category_selector.dart';
import 'package:urban_eye/view/report/widgets/waste_type_selector.dart';
import 'package:urban_eye/viewmodel/offline_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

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
    context.read<OfflineViewModel>().isOnline();
    descriptionController = TextEditingController(text: vm.draft?.description ?? "");
    if (!vm.isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => vm.detectLocation());
    }
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveOffline(ReportViewModel vm, OfflineViewModel offline) async {
    final user = context.read<UserViewModel>().currentUser;
    if (user == null) return;
    final problem = vm.validate();
    if (problem != null) {
      Fluttertoast.showToast(msg: tr(problem));
      return;
    }
    final ok = await offline.saveOffline(vm.draft!, user);
    if (!mounted) return;
    if (!ok) {
      Fluttertoast.showToast(msg: tr(offline.error ?? "Could not save"));
      return;
    }
    Fluttertoast.showToast(
      msg: tr("No internet - report saved on your phone. It will upload automatically."),
      toastLength: Toast.LENGTH_LONG,
    );
    Navigator.pop(context);
  }

  Future<void> _submit(ReportViewModel vm) async {
    FocusScope.of(context).unfocus();
    vm.setDescription(descriptionController.text);
    final user = context.read<UserViewModel>().currentUser;
    if (user == null) return;
    final offline = context.read<OfflineViewModel>();
    final online = await offline.isOnline();

    if (!online && !vm.isEditing) {
      await _saveOffline(vm, offline);
      return;
    }

    final success = await vm.submit(user);
    if (!mounted) return;
    if (!success) {
      if (!vm.isEditing && ConnectivityService.isNetworkError(vm.error ?? "")) {
        await _saveOffline(vm, offline);
        return;
      }
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not submit"));
      return;
    }
    if (vm.isEditing) {
      Fluttertoast.showToast(msg: tr("Report updated - tracking ID unchanged"));
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ReportSuccessScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final draft = vm.draft;
    if (draft == null) {
      return const Scaffold(body: Center(child: TText("No report started")));
    }
    final category = Categories.byKey(draft.category);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          vm.isEditing
              ? "${tr("Edit")} ${vm.editing!.trackingId}"
              : "${tr("Report")} ${category.name}",
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          if (!vm.isEditing) const OfflineBanner(),
          const MediaPickerSection(),
          if (draft.category == Categories.road && !vm.isEditing)
            const PotholeSuggestionCard(),
          const SubCategorySelector(),

          if (draft.category == Categories.waste) const WasteTypeSelector(),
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
          const AnonymousSwitchCard(),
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
              child: TText(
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