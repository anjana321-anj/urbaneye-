import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/splash/role_router.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

/// US-01.3: a new number creates a citizen account.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  TextEditingController nameController = TextEditingController();
  int? ward;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> _save(AuthViewModel vm) async {
    if (ward == null) {
      showToast("Select your ward");
      return;
    }
    final success = await vm.registerCitizen(nameController.text, ward!);
    if (!mounted) return;
    if (success) {
      await RoleRouter.goNext(context);
    } else {
      showToast(vm.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Create your account"),
        actions: [
          TextButton(
            onPressed: () => RoleRouter.logout(context),
            child: const Text("Cancel"),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Your name is shown on public reports unless you choose to post anonymously. Your phone number is never shown.",
              style: TextStyle(color: AppColors.textGrey, height: 1.4),
            ),
            const SizedBox(height: 24),
            AppTextField(
              controller: nameController,
              label: "Full name",
              hint: "e.g. Bijan Gaire",
            ),
            const SizedBox(height: 16),
            WardDropdown(
              value: ward,
              label: "Your ward (for collection schedule)",
              onChanged: (v) => setState(() => ward = v),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              label: "Continue",
              loading: vm.loading,
              onPressed: () => _save(vm),
            ),
          ],
        ),
      ),
    );
  }
}
