import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';

/// Sprint 3 - US-21: the traffic police address that verified parking
/// reports are emailed to.
class TrafficPoliceSettingsScreen extends StatefulWidget {
  const TrafficPoliceSettingsScreen({super.key});

  @override
  State<TrafficPoliceSettingsScreen> createState() => _TrafficPoliceSettingsScreenState();
}

class _TrafficPoliceSettingsScreenState extends State<TrafficPoliceSettingsScreen> {
  TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final vm = context.read<AdminViewModel>();
      await vm.loadTrafficPoliceEmail();
      emailController.text = vm.trafficPoliceEmail ?? "";
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> _save(AdminViewModel vm) async {
    final ok = await vm.saveTrafficPoliceEmail(emailController.text);
    Fluttertoast.showToast(msg: tr(ok ? "Saved" : (vm.error ?? "Could not save")));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.parking,
      child: Scaffold(
        appBar: AppBar(title: const TText("Traffic police email")),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TText(
                "Verified parking reports are emailed here when you tap 'Forward to Traffic Police'.",
                style: TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: emailController,
                label: "Traffic police email",
                hint: "traffic@nepalpolice.gov.np",
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.local_police_outlined,
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: "Save", loading: vm.loading, onPressed: () => _save(vm)),
            ],
          ),
        ),
      ),
    );
  }
}
