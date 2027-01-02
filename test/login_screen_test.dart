import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_theme.dart';
import 'package:urban_eye/repository/user_repo.dart';
import 'package:urban_eye/view/authentication/login_screen.dart';
import 'package:urban_eye/viewmodel/language_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

class _FakeUserRepo extends Fake implements UserRepo {}

Widget _app({bool playIntro = false}) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageViewModel()),
        ChangeNotifierProvider(
            create: (_) => UserViewModel(userRepo: _FakeUserRepo())),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: LoginScreen(playIntro: playIntro),
      ),
    );

void main() {
  tearDown(() => AppLanguage.code = AppLanguage.english);

  for (final size in const [Size(320, 568), Size(411, 914), Size(800, 1280)]) {
    for (final code in const [AppLanguage.english, AppLanguage.nepali]) {
      testWidgets("intro, sign up and back fit on $size ($code)", (tester) async {
        AppLanguage.code = code;
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_app(playIntro: true));
        for (int i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.byType(TextFormField), findsNWidgets(2));

        final signUp = find.text(tr("Don't have an account? Sign up"));
        await tester.ensureVisible(signUp);
        await tester.pumpAndSettle();
        await tester.tap(signUp);
        await tester.pumpAndSettle();
        expect(find.text(tr("Full name")), findsOneWidget);
        expect(find.text(tr("Mobile number")), findsOneWidget);
        expect(find.text(tr("Register")), findsOneWidget);

        // system back returns to the login form instead of closing the app
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text(tr("Full name")), findsNothing);
        expect(find.text(tr("Log In")), findsOneWidget);
      });
    }
  }

  testWidgets("typed email is kept when switching to sign up", (tester) async {
    tester.view.physicalSize = const Size(411, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.enterText(find.byType(TextFormField).first, "a@b.com");
    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pumpAndSettle();
    expect(find.text("a@b.com"), findsOneWidget);
  });
}
