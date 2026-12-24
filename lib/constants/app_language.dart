import 'package:shared_preferences/shared_preferences.dart';
import 'package:urban_eye/constants/app_strings_ne.dart';

/// US-03 Bilingual app (Nepali + English).
///
/// Every text in the app is written in English and passed through [tr].
/// When Nepali is selected, [tr] returns the Nepali text from
/// app_strings_ne.dart (or the English text if no translation exists).
/// The choice is saved, so it is remembered next time the app opens.
class AppLanguage {
  static const String english = "en";
  static const String nepali = "ne";
  static const String _key = "language";

  static String code = english;

  static bool get isNepali => code == nepali;

  /// Called once in main() before runApp.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    code = prefs.getString(_key) ?? english;
  }

  static Future<void> save(String value) async {
    code = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, value);
  }
}

/// Translate an English text to the selected language.
String tr(String english) {
  if (AppLanguage.code != AppLanguage.nepali) return english;
  return nepaliStrings[english] ?? english;
}
