import 'dart:io';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// US-16: reads the vehicle number plate from a parking photo.
/// Uses on-device ML Kit: Devanagari for Nepali plates and Latin for
/// embossed English plates. Works offline and returns in a few seconds.
class OcrService {
  static const Duration timeout = Duration(seconds: 5);

  static Future<String?> readPlate(File photo) async {
    final input = InputImage.fromFile(photo);
    final devanagari =
        TextRecognizer(script: TextRecognitionScript.devanagiri);
    final latin = TextRecognizer(script: TextRecognitionScript.latin);

    try {
      final results = await Future.wait([
        devanagari.processImage(input),
        latin.processImage(input),
      ]).timeout(timeout);

      final candidates = <String>[];
      for (final recognised in results) {
        for (final block in recognised.blocks) {
          for (final line in block.lines) {
            candidates.add(line.text.trim());
          }
        }
      }
      return pickPlate(candidates);
    } catch (_) {
      return null; // UI then asks the user to type the number
    } finally {
      await devanagari.close();
      await latin.close();
    }
  }

  /// Nepali plates look like "बा २ प ४५६७" (old) or "BA 2 PA 4567" /
  /// "Bagmati 01-002 Pa 1234" (new embossed).
  static String? pickPlate(List<String> lines) {
    final nepali = RegExp(r'[ऀ-ॿ]{1,3}\s*[०-९0-9]{1,2}\s*[ऀ-ॿ]{1,3}\s*[०-९0-9]{1,4}');
    final english = RegExp(r'[A-Za-z]{1,8}\s*[0-9]{1,3}[-\s]*[0-9]{0,3}\s*[A-Za-z]{1,3}\s*[0-9]{1,4}');

    for (final line in lines) {
      final m = nepali.firstMatch(line);
      if (m != null) return m.group(0)!.trim();
    }
    for (final line in lines) {
      final m = english.firstMatch(line);
      if (m != null) return m.group(0)!.toUpperCase().trim();
    }
    // fall back to the longest line that contains digits
    final withDigits = lines
        .where((l) => RegExp(r'[0-9०-९]').hasMatch(l) && l.length >= 4)
        .toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    return withDigits.isEmpty ? null : withDigits.first;
  }
}
