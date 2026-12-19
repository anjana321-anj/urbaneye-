import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/authentication/widgets/auth_header.dart';
import 'package:urban_eye/view/authentication/widgets/email_field.dart';
import 'package:urban_eye/view/authentication/widgets/password_field.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-01.3: a new email creates a citizen account.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  int? ward;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    contactController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _register(UserViewModel vm) async {
    FocusScope.of(context).unfocus();
    final success = await vm.register(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
      contact: contactController.text,
      ward: ward,
    );
    if (!mounted) return;
    if (success) {
      Fluttertoast.showToast(msg: tr("Account created. A verification link was sent to your email."));
      await RoleRouter.goNext(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Registration failed"));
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
              title: "Create your account",
              subtitle:
                  "Your name is shown on public reports unless you post anonymously. Your email and phone are never shown.",
              showLogo: false,
            ),
            AppTextField(
              controller: nameController,
              label: "Full name",
              hint: "e.g. Bijan Gaire",
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: 16),
            EmailField(controller: emailController),
            const SizedBox(height: 16),
            AppTextField(
              controller: contactController,
              label: "Mobile number",
              hint: "98XXXXXXXX",
              keyboardType: TextInputType.phone,
              maxLength: 10,
              prefixIcon: Icons.phone_outlined,
            ),
            const SizedBox(height: 4),
            WardDropdown(
              value: ward,
              label: "Your ward",
              onChanged: (value) => setState(() => ward = value),
            ),
            const SizedBox(height: 16),
            PasswordField(controller: passwordController),
            const SizedBox(height: 24),
            PrimaryButton(
              label: "Register",
              loading: vm.loading,
              onPressed: () => _register(vm),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const TText("Already have an account? Log in"),
            ),
          ],
        ),
      ),
    );
  }
}
