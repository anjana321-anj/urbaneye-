import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/authentication/widgets/auth_header.dart';
import 'package:urban_eye/view/authentication/widgets/email_field.dart';
import 'package:urban_eye/view/authentication/widgets/password_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-65: an invited Department Admin / Field Worker activates the account
/// the first time by choosing a password. After that they use Log In.
class StaffActivationScreen extends StatefulWidget {
  const StaffActivationScreen({super.key});

  @override
  State<StaffActivationScreen> createState() => _StaffActivationScreenState();
}

class _StaffActivationScreenState extends State<StaffActivationScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _activate(UserViewModel vm) async {
    FocusScope.of(context).unfocus();
    final success =
        await vm.activateStaff(emailController.text, passwordController.text);
    if (!mounted) return;
    if (success) {
      await RoleRouter.goNext(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Activation failed"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          children: [
            const AuthHeader(
              title: "Activate staff account",
              subtitle:
                  "Use the email from your invitation and choose a password (at least 6 characters).",
              showLogo: false,
            ),
            EmailField(controller: emailController, label: "Invited email"),
            const SizedBox(height: 16),
            PasswordField(controller: passwordController, label: "Choose a password"),
            const SizedBox(height: 24),
            PrimaryButton(
              label: "Activate account",
              loading: vm.loading,
              onPressed: () => _activate(vm),
            ),
          ],
        ),
      ),
    );
  }
}
