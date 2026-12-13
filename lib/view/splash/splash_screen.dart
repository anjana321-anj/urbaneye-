import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';
import 'package:urban_eye/view/splash/role_router.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

/// US-01.4: the user stays logged in until they log out.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final auth = context.read<AuthViewModel>();
    await Future.wait([
      auth.loadCurrentUser(),
      Future.delayed(const Duration(milliseconds: 900)),
    ]);
    if (!mounted) return;
    if (auth.error != null && auth.error!.isNotEmpty) showToast(auth.error);
    await RoleRouter.goNext(context);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppLogo(size: 84, light: true),
            SizedBox(height: 16),
            Text(
              "Urban Eye",
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
            SizedBox(height: 6),
            Text(
              "See it. Report it. Fix it.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            SizedBox(height: 40),
            SizedBox(
              height: 26,
              width: 26,
              child: CircularProgressIndicator(
                  strokeWidth: 2.5, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple drawn logo (eye inside a rounded square) - no image asset needed.
class AppLogo extends StatelessWidget {
  final double size;
  final bool light;

  const AppLogo({super.key, this.size = 64, this.light = false});

  @override
  Widget build(BuildContext context) {
    final bg = light ? Colors.white : AppColors.primary;
    final fg = light ? AppColors.primary : Colors.white;
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.remove_red_eye_outlined, color: fg, size: size * 0.58),
          Positioned(
            right: size * 0.14,
            top: size * 0.14,
            child: Container(
              height: size * 0.16,
              width: size * 0.16,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
