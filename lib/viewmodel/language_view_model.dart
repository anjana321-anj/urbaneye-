import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_strings_ne.dart';

class LanguageViewModel extends ChangeNotifier {
  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;
  bool get isNepali => _language == AppLanguage.nepali;

  LanguageViewModel() {
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getString(AppLanguageConstants.key);
    if (val == 'nepali') {
      _language = AppLanguage.nepali;
      notifyListeners();
    }
  }

  Future<void> setLanguage(AppLanguage lang) async {
    _language = lang;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppLanguageConstants.key,
      lang == AppLanguage.nepali ? 'nepali' : 'english',
    );
  }

  String tr(String text) {
    if (_language == AppLanguage.nepali) {
      return nepaliStrings[text] ?? text;
    }
    return text;
  }
}
