import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/services/watermark_service.dart';

void main() {
  group('WatermarkService Unit Tests', () {
    test('formatCoordinates returns ward and truncated lat/lng', () {
      final formatted = WatermarkService.formatCoordinates(27.7172431, 85.3240212, ward: 4);
      expect(formatted, contains('Ward 4'));
      expect(formatted, contains('27.71724'));
      expect(formatted, contains('85.32402'));
    });

    test('generateWatermarkText creates URBAN EYE prefixed label', () {
      final text = WatermarkService.generateWatermarkText(
        dateTime: DateTime(2026, 12, 10, 8, 15),
        latitude: 27.71,
        longitude: 85.32,
        ward: 2,
      );
      expect(text, startsWith('URBAN EYE'));
      expect(text, contains('2026-12-10 08:15:00'));
    });
  });
}
