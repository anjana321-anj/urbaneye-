import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/authentication/forget_password.dart';
import 'package:urban_eye/view/authentication/staff_activation_screen.dart';
import 'package:urban_eye/view/authentication/widgets/auth_link_button.dart';
import 'package:urban_eye/view/authentication/widgets/auth_wave_painter.dart';
import 'package:urban_eye/view/authentication/widgets/brand_lockup.dart';
import 'package:urban_eye/view/authentication/widgets/email_field.dart';
import 'package:urban_eye/view/authentication/widgets/password_field.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/language_toggle.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/common/widgets/ward_dropdown.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-01 / US-02: one email login for every role
/// (Citizen, Field Worker, Department Admin, Super Admin).
/// US-01.3: "Sign up" turns the same screen into the citizen registration.
/// US-03: Nepali / English toggle at the top.
class LoginScreen extends StatefulWidget {
  /// True when opened from the splash: continues its blue screen with the
  /// centered logo and sweeps the waves and the form in.
  final bool playIntro;

  const LoginScreen({super.key, this.playIntro = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController contactController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final ScrollController _scroll = ScrollController();
  int? ward;
  bool _signUp = false;

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
    value: widget.playIntro ? 0 : 1,
  );
  late final AnimationController _mode = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _intro.value = 1;
    } else {
      _intro.forward();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _mode.dispose();
    _scroll.dispose();
    nameController.dispose();
    emailController.dispose();
    contactController.dispose();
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

  void _setSignUp(bool value) {
    if (context.read<UserViewModel>().loading || value == _signUp) return;
    FocusScope.of(context).unfocus();
    setState(() => _signUp = value);
    if (MediaQuery.disableAnimationsOf(context)) {
      _mode.value = value ? 1 : 0;
    } else {
      value ? _mode.forward() : _mode.reverse();
    }
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.animateTo(0,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _open(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  static double _part(double t, double begin, double end,
          [Curve curve = Curves.easeOutCubic]) =>
      Interval(begin, end, curve: curve).transform(t);

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<UserViewModel>();

    return PopScope(
      canPop: !_signUp,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setSignUp(false);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: AnimatedBuilder(
            animation: Listenable.merge([_intro, _mode]),
            builder: (context, _) => _body(context, vm),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, UserViewModel vm) {
    final media = MediaQuery.of(context);
    final height = media.size.height;
    final intro = _intro.value;
    final mode = _mode.value;
    final morph = Curves.easeInOutCubic.transform(mode);

    final top = media.padding.top;
    final loginHeader = (height * 0.44).clamp(top + 250.0, 480.0);
    final signUpHeader = (height * 0.34).clamp(top + 235.0, 420.0);
    final header = loginHeader + (signUpHeader - loginHeader) * morph;
    final sheetOffset =
        (1 - _part(intro, 0.22, 0.95, Curves.easeInOutCubic)) * (height - header + 90);

    return SingleChildScrollView(
      controller: _scroll,
      physics: intro < 1 ? const NeverScrollableScrollPhysics() : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: height),
        child: CustomPaint(
          painter: AuthWavePainter(
            intro: intro,
            mode: mode,
            headerHeight: header,
            screenHeight: height,
            sheetOffset: sheetOffset,
          ),
          child: Stack(
            children: [
              ClipRect(
                child: Padding(
                  padding: EdgeInsets.only(top: header),
                  child: Transform.translate(
                    offset: Offset(0, sheetOffset),
                    child: _form(vm, mode, media.padding.bottom),
                  ),
                ),
              ),
              ..._headerTexts(header, intro, mode),
              _logo(height, top, intro, mode),
              _topBar(top, intro, mode),
            ],
          ),
        ),
      ),
    );
  }

  /// The logo glides from the middle of the splash to the top left corner.
  Widget _logo(double height, double top, double intro, double mode) {
    final t = _part(intro, 0, 0.62, Curves.easeInOutCubic);
    final align = Alignment.lerp(Alignment.center, Alignment.topLeft, t)!;
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: height,
      child: IgnorePointer(
        child: Padding(
          padding: EdgeInsets.only(left: 24 * t, top: (top + 14) * t),
          child: Align(
            alignment: align,
            child: Transform.scale(
              scale: 1 - 0.42 * t,
              alignment: align,
              child: Opacity(
                opacity: 1 - _part(mode, 0, 0.35),
                child: const BrandLockup(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar(double top, double intro, double mode) {
    final toggle = _part(intro, 0.65, 1) * (1 - _part(mode, 0, 0.35));
    final back = _part(mode, 0.6, 1);
    return Positioned(
      left: 12,
      right: 20,
      top: top + 8,
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (back > 0)
            Opacity(
              opacity: back,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => _setSignUp(false),
                icon: const Icon(Icons.arrow_back, size: 20),
                label: const TText("Back"),
              ),
            )
          else
            const SizedBox.shrink(),
          // US-03: language toggle on the login screen
          if (toggle > 0)
            Opacity(opacity: toggle, child: const _HeaderLanguageToggle()),
        ],
      ),
    );
  }

  List<Widget> _headerTexts(double header, double intro, double mode) {
    final login = _part(intro, 0.55, 0.9) * (1 - _part(mode, 0, 0.3));
    final loginSub = _part(intro, 0.68, 1) * (1 - _part(mode, 0, 0.3));
    return [
      if (login > 0)
        _HeaderText(
          bottomAt: header * 0.93,
          title: "Welcome back",
          subtitle: "Log in to report problems in your ward.",
          titleProgress: login,
          subtitleProgress: loginSub,
        ),
      if (mode > 0.45)
        _HeaderText(
          bottomAt: header * 0.93,
          title: "Create your account",
          subtitle: "Only your name appears on public reports, unless you post anonymously.",
          titleProgress: _part(mode, 0.45, 0.9),
          subtitleProgress: _part(mode, 0.6, 1),
        ),
    ];
  }

  Widget _form(UserViewModel vm, double mode, double bottomInset) {
    final theme = Theme.of(context);
    const line = UnderlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFD5DDE6)),
    );
    return Theme(
      data: theme.copyWith(
        inputDecorationTheme: const InputDecorationTheme(
          filled: false,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
          prefixIconColor: AppColors.primary,
          suffixIconColor: AppColors.textGrey,
          labelStyle: TextStyle(color: AppColors.textGrey),
          border: line,
          enabledBorder: line,
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 28, 24, 16 + bottomInset),
        child: Column(
          children: [
            _Collapsible(
              shown: _part(mode, 0.35, 0.8),
              child: AppTextField(
                controller: nameController,
                label: "Full name",
                hint: "e.g. Bijan Gaire",
                prefixIcon: Icons.person_outline,
              ),
            ),
            EmailField(controller: emailController),
            _Collapsible(
              shown: _part(mode, 0.45, 0.9),
              child: Column(
                children: [
                  AppTextField(
                    controller: contactController,
                    label: "Mobile number",
                    hint: "98XXXXXXXX",
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    prefixIcon: Icons.phone_outlined,
                  ),
                  WardDropdown(
                    value: ward,
                    label: "Your ward",
                    onChanged: (value) => setState(() => ward = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            PasswordField(controller: passwordController),
            _Collapsible(
              shown: 1 - _part(mode, 0, 0.4),
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _open(const ForgetPasswordScreen()),
                  child: const TText("Forget Password?"),
                ),
              ),
            ),
            SizedBox(height: 12 + 12 * mode),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              // the old button stays solid below, so only the label fades
              switchOutCurve: const Threshold(0.01),
              child: PrimaryButton(
                key: ValueKey(_signUp),
                label: _signUp ? "Register" : "Log In",
                loading: vm.loading,
                onPressed: () => _signUp ? _register(vm) : _login(vm),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              switchInCurve: const Interval(0.5, 1),
              switchOutCurve: const Interval(0.5, 1),
              child: AuthLinkButton(
                key: ValueKey(_signUp),
                text: _signUp
                    ? "Already have an account? Log in"
                    : "Don't have an account? Sign up",
                onPressed: () => _setSignUp(!_signUp),
              ),
            ),
            _Collapsible(
              shown: 1 - _part(mode, 0, 0.5),
              child: AuthLinkButton(
                text: "Invited as staff? Activate your account",
                icon: Icons.badge_outlined,
                onPressed: () => _open(const StaffActivationScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Title and subtitle standing on the lower edge of the header.
class _HeaderText extends StatelessWidget {
  final double bottomAt;
  final String title;
  final String subtitle;
  final double titleProgress;
  final double subtitleProgress;

  const _HeaderText({
    required this.bottomAt,
    required this.title,
    required this.subtitle,
    required this.titleProgress,
    required this.subtitleProgress,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Positioned(
      left: 24,
      top: 0,
      height: bottomAt,
      width: width * 0.74,
      child: IgnorePointer(
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              WipeReveal(
                progress: titleProgress,
                child: TText(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    height: 1.15,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              WipeReveal(
                progress: subtitleProgress,
                child: TText(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFFDCEBF7),
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The language toggle on a dark pill, readable on top of the waves.
class _HeaderLanguageToggle extends StatelessWidget {
  const _HeaderLanguageToggle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: const ShapeDecoration(
        color: Color(0xB30A2A4D),
        shape: StadiumBorder(),
      ),
      child: Theme(
        data: theme.copyWith(
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          colorScheme: theme.colorScheme.copyWith(
            onSurface: Colors.white,
            outline: Colors.white54,
            secondaryContainer: Colors.white,
            onSecondaryContainer: AppColors.primaryDark,
          ),
        ),
        child: const LanguageToggle(),
      ),
    );
  }
}

/// Grows / shrinks and fades a form row; removed completely at 0.
class _Collapsible extends StatelessWidget {
  final double shown;
  final Widget child;

  const _Collapsible({required this.shown, required this.child});

  @override
  Widget build(BuildContext context) {
    if (shown <= 0) return const SizedBox.shrink();
    return ClipRect(
      clipBehavior: shown < 1 ? Clip.hardEdge : Clip.none,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: shown,
        child: Opacity(opacity: shown, child: child),
      ),
    );
  }
}
