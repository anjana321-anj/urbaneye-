import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/app_logo.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-01.4: the user stays logged in until they log out.
/// Checks the saved userId (SharedPreferences) + Firebase session, then
/// opens the right home for the role, or the login screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => getData());
  }

  Future<void> getData() async {
    final vm = context.read<UserViewModel>();
    await Future.wait([
      vm.loadCurrentUser(),
      Future.delayed(const Duration(seconds: 2)),
    ]);
    if (!mounted) return;
    if ((vm.error ?? "").isNotEmpty) {
      Fluttertoast.showToast(msg: vm.error!);
    }
    await RoleRouter.goNext(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 96),
            const SizedBox(height: 18),
            const Text(
              "Urban Eye",
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              "See it. Report it. Fix it.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 40),
            SpinKitThreeBounce(color: Colors.white, size: 24),
          ],
        ),
      ),
    );
  }
}
