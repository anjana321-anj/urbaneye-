import 'package:urban_eye/constants/abusive_words.dart';

/// US-04.4: abusive words in descriptions and comments are filtered.
/// Every letter of an abusive word is replaced with "*".
/// Pure Dart, covered by the unit tests.
class ProfanityFilter {
  static final List<RegExp> _latin = AbusiveWords.latin
      .map((w) => RegExp(
            r'(?<![A-Za-z])' + RegExp.escape(w).replaceAll(' ', r'\s+') + r'(?![A-Za-z])',
            caseSensitive: false,
          ))
      .toList();

  static bool hasAbuse(String text) {
    if (_latin.any((r) => r.hasMatch(text))) return true;
    return AbusiveWords.devanagari.any(text.contains);
  }

  static String clean(String text) {
    var result = text;
    for (final r in _latin) {
      result = result.replaceAllMapped(r, (m) => _stars(m.group(0)!));
    }
    for (final w in AbusiveWords.devanagari) {
      result = result.replaceAll(w, _stars(w));
    }
    return result;
  }

  static String _stars(String word) =>
      word.split('').map((c) => c.trim().isEmpty ? c : '*').join();
}
