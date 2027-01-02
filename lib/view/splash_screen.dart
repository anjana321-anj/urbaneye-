import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_images.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/authentication/login_screen.dart';
import 'package:urban_eye/view/authentication/widgets/brand_lockup.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// UrbanEye AI splash screen: the logo comes together on the brand blue.
/// US-01.4: the user stays logged in until they log out - the saved userId
/// (SharedPreferences) + Firebase session decide where to go next.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  bool _slow = false; // profile still loading after the animation

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => getData());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _playLogo() async {
    // decode the logo first, otherwise it appears halfway the animation
    await precacheImage(const AssetImage(appLogoEye), context);
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      await _controller.forward().orCancel.catchError((_) {});
    }
    await Future.delayed(const Duration(milliseconds: 400));
  }

  Future<void> getData() async {
    final vm = context.read<UserViewModel>();
    final user = vm.loadCurrentUser();
    await _playLogo();
    if (!mounted) return;
    setState(() => _slow = true);
    await user;
    if (!mounted) return;
    if ((vm.error ?? "").isNotEmpty) {
      Fluttertoast.showToast(msg: tr(vm.error!));
    }
    if (vm.currentUser != null) {
      await RoleRouter.goNext(context);
      return;
    }
    // no page transition: the login screen starts with this same picture
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: Duration.zero,
        pageBuilder: (context, _, __) => const LoginScreen(playIntro: true),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          children: [
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) => BrandLockup(progress: _controller.value),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.85),
              child: AnimatedOpacity(
                opacity: _slow ? 1 : 0,
                duration: const Duration(milliseconds: 400),
                child: const SpinKitThreeBounce(color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
