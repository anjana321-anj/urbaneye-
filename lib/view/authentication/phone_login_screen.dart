import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/authentication/otp_screen.dart';
import 'package:urban_eye/view/authentication/staff_login_screen.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/splash/role_router.dart';
import 'package:urban_eye/view/splash/splash_screen.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

/// US-01: register and log in with a Nepali mobile number + OTP.
class PhoneLoginScreen extends StatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  State<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends State<PhoneLoginScreen> {
  TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp(AuthViewModel vm) async {
    FocusScope.of(context).unfocus();
    final success = await vm.sendOtp(phoneController.text);
    if (!mounted) return;
    if (!success) {
      showToast(vm.error);
      return;
    }
    if (vm.autoVerified) {
      await RoleRouter.goNext(context);
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const OtpScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              const AppLogo(size: 64),
              const SizedBox(height: 28),
              const Text(
                "Welcome to Urban Eye",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              const Text(
                "Report problems in your ward and track them until they are fixed. Log in with your mobile number - no password needed.",
                style: TextStyle(color: AppColors.textGrey, height: 1.4),
              ),
              const SizedBox(height: 32),
              AppTextField(
                controller: phoneController,
                label: "Mobile number",
                hint: "98XXXXXXXX",
                keyboardType: TextInputType.phone,
                maxLength: 10,
                prefix: const Padding(
                  padding: EdgeInsets.only(left: 14, right: 8),
                  child: Center(
                    widthFactor: 1,
                    child: Text("+977",
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: "Send OTP",
                loading: vm.loading,
                onPressed: () => _sendOtp(vm),
              ),
              const SizedBox(height: 12),
              const Text(
                "We send a 6-digit code by SMS. A new number creates an account automatically.",
                style: TextStyle(fontSize: 12.5, color: AppColors.textGrey),
              ),
              const SizedBox(height: 40),
              const Divider(),
              Center(
                child: TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const StaffLoginScreen()),
                  ),
                  icon: const Icon(Icons.badge_outlined),
                  label: const Text("Staff login (admins & field workers)"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
