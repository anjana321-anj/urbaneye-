import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/authentication/forget_password.dart';
import 'package:urban_eye/view/authentication/register_screen.dart';
import 'package:urban_eye/view/authentication/staff_activation_screen.dart';
import 'package:urban_eye/view/authentication/widgets/auth_header.dart';
import 'package:urban_eye/view/authentication/widgets/auth_link_button.dart';
import 'package:urban_eye/view/authentication/widgets/email_field.dart';
import 'package:urban_eye/view/authentication/widgets/or_divider.dart';
import 'package:urban_eye/view/authentication/widgets/password_field.dart';
import 'package:urban_eye/view/common/widgets/language_toggle.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-01 / US-02: one email login for every role
/// (Citizen, Field Worker, Department Admin, Super Admin).
/// US-03: Nepali / English toggle at the top.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login(UserViewModel vm) async {
    FocusScope.of(context).unfocus();
    final success = await vm.login(emailController.text, passwordController.text);
    if (!mounted) return;
    if (success) {
      await RoleRouter.goNext(context);
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Login failed"));
    }
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // US-03: language toggle on the login screen
              const Align(alignment: Alignment.centerRight, child: LanguageToggle()),
              const SizedBox(height: 8),
              const AuthHeader(
                title: "Welcome to UrbanEye AI",
                subtitle:
                    "Log in with your email to report problems in your ward and track them until they are fixed.",
              ),
              EmailField(controller: emailController),
              const SizedBox(height: 16),
              PasswordField(controller: passwordController),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _open(const ForgetPasswordScreen()),
                  child: const TText("Forget Password?"),
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: "Log In",
                loading: vm.loading,
                onPressed: () => _login(vm),
              ),
              const SizedBox(height: 8),
              AuthLinkButton(
                text: "Don't have an account? Sign up",
                onPressed: () => _open(const RegisterScreen()),
              ),
              const OrDivider(),
              AuthLinkButton(
                text: "Invited as staff? Activate your account",
                icon: Icons.badge_outlined,
                onPressed: () => _open(const StaffActivationScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
