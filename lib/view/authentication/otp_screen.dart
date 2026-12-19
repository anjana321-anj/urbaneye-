import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/splash/role_router.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

/// US-01: OTP expires after 5 minutes and allows at most 3 wrong attempts.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  TextEditingController otpController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = AppRules.otpExpiryMinutes * 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = AppRules.otpExpiryMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_secondsLeft > 0) _secondsLeft--;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  String get _countdown {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  Future<void> _verify(AuthViewModel vm) async {
    if (otpController.text.trim().length != 6) {
      showToast("Enter the 6-digit OTP");
      return;
    }
    final success = await vm.verifyOtp(otpController.text);
    if (!mounted) return;
    if (success) {
      await RoleRouter.goNext(context);
    } else {
      showToast(vm.error);
      otpController.clear();
    }
  }

  Future<void> _resend(AuthViewModel vm) async {
    final digits = vm.phone.replaceFirst(AppRules.nepalCountryCode, "");
    final success = await vm.sendOtp(digits);
    if (!mounted) return;
    if (success) {
      showToast("A new OTP has been sent");
      _startTimer();
      if (vm.autoVerified) await RoleRouter.goNext(context);
    } else {
      showToast(vm.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();
    final blocked = vm.attemptsLeft <= 0 || _secondsLeft == 0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Enter OTP",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              "We sent a 6-digit code to ${vm.phone}",
              style: const TextStyle(color: AppColors.textGrey),
            ),
            const SizedBox(height: 28),
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 26, letterSpacing: 14, fontWeight: FontWeight.w700),
              decoration: const InputDecoration(counterText: "", hintText: "------"),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _secondsLeft > 0 ? "Code expires in $_countdown" : "Code expired",
                  style: TextStyle(
                    color: _secondsLeft > 0 ? AppColors.textGrey : AppColors.danger,
                  ),
                ),
                Text(
                  "${vm.attemptsLeft.clamp(0, AppRules.otpMaxWrongAttempts)} attempts left",
                  style: TextStyle(
                    color: vm.attemptsLeft > 1 ? AppColors.textGrey : AppColors.danger,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: "Verify & continue",
              loading: vm.loading,
              onPressed: blocked ? null : () => _verify(vm),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: vm.loading ? null : () => _resend(vm),
                child: const Text("Didn't get it? Send a new OTP"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
