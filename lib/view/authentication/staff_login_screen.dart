import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/splash/role_router.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

/// US-02 / US-65: Department Admins, Field Workers and the Super Admin log
/// in with the email they were invited with. First time they activate the
/// account by choosing a password.
class StaffLoginScreen extends StatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  State<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends State<StaffLoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  bool visibility = true;
  bool activateMode = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthViewModel vm) async {
    FocusScope.of(context).unfocus();
    final success = activateMode
        ? await vm.activateStaff(emailController.text, passwordController.text)
        : await vm.staffLogin(emailController.text, passwordController.text);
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
      appBar: AppBar(title: const Text("Staff login")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              activateMode ? "Activate your account" : "Welcome back",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              activateMode
                  ? "Use the email in your invitation and choose a password (at least 6 characters)."
                  : "For Department Admins, Field Workers and the Super Admin.",
              style: const TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 28),
            AppTextField(
              controller: emailController,
              label: "Email",
              hint: "name@kathmandu.gov.np",
              keyboardType: TextInputType.emailAddress,
              prefix: const Icon(Icons.email_outlined),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: passwordController,
              label: activateMode ? "Choose a password" : "Password",
              obscureText: visibility,
              prefix: const Icon(Icons.lock_outline),
              suffix: IconButton(
                onPressed: () => setState(() => visibility = !visibility),
                icon: Icon(
                  visibility ? Icons.visibility : Icons.visibility_off,
                ),
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: activateMode ? "Activate account" : "Log in",
              loading: vm.loading,
              onPressed: () => _submit(vm),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => setState(() => activateMode = !activateMode),
                child: Text(activateMode
                    ? "Already activated? Log in"
                    : "First time? Activate account"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
