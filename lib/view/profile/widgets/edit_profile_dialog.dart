import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Citizen edits name, mobile number and ward.
void showEditProfileDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const EditProfileDialog(),
  );
}

class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({super.key});

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController nameController;
  late TextEditingController contactController;
  int? ward;

  @override
  void initState() {
    super.initState();
    final user = context.read<UserViewModel>().currentUser;
    nameController = TextEditingController(text: user?.name ?? "");
    contactController = TextEditingController(text: user?.contact ?? "");
    ward = user?.homeWard;
  }

  @override
  void dispose() {
    nameController.dispose();
    contactController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final vm = context.read<UserViewModel>();
    if (ward == null) {
      Fluttertoast.showToast(msg: tr("Select your ward"));
      return;
    }
    final ok = await vm.editProfile(nameController.text, contactController.text, ward!);
    if (!mounted) return;
    if (ok) {
      context.read<ScheduleViewModel>().loadForWard(ward!);
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not save"));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const TText("Edit profile"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppTextField(controller: nameController, label: "Full name"),
            const SizedBox(height: 12),
            AppTextField(
              controller: contactController,
              label: "Mobile number",
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            WardDropdown(
              value: ward,
              onChanged: (value) => setState(() => ward = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const TText("Cancel"),
        ),
        TextButton(onPressed: _save, child: const TText("Save")),
      ],
    );
  }
}
