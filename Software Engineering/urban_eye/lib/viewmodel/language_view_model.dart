import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';

/// US-03 Bilingual app (Nepali + English).
/// The toggle is on the login screen and in the profile settings;
/// the choice is saved and remembered next time the app opens.
class LanguageViewModel extends ChangeNotifier {
  String get code => AppLanguage.code;

  bool get isNepali => AppLanguage.isNepali;

  Future<void> setLanguage(String code) async {
    if (code == AppLanguage.code) return;
    await AppLanguage.save(code);
    notifyListeners();
  }
}
