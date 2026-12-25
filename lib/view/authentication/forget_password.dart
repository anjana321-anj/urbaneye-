import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/authentication/widgets/auth_header.dart';
import 'package:urban_eye/view/authentication/widgets/email_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sends a password reset link to the email.
class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  TextEditingController emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> _send(UserViewModel vm) async {
    final res = await vm.forgetPassword(emailController.text);
    if (!mounted) return;
    if (res) {
      Fluttertoast.showToast(msg: tr("Reset link sent to ${emailController.text.trim()}"));
      Navigator.pop(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not send email"));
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
              title: "Forget password",
              subtitle: "Enter your email and we will send you a link to set a new password.",
              showLogo: false,
            ),
            EmailField(controller: emailController),
            const SizedBox(height: 24),
            PrimaryButton(
              label: "Send reset link",
              icon: Icons.send,
              loading: vm.loading,
              onPressed: () => _send(vm),
            ),
          ],
        ),
      ),
    );
  }
}
