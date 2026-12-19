import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/garbage_request_model.dart';

void main() {
  group('Waste Report Validation Tests', () {
    test('identifies hazardous waste request correctly', () {
      final req = GarbageRequestModel(
        id: 'w_01',
        reporterUid: 'u_1',
        wardNumber: 4,
        wasteType: ReportCategories.garbagePile,
        address: 'Baneshwor Chowk',
        isHazardous: true,
      );

      expect(req.isHazardous, isTrue);
      expect(req.wardNumber, equals(4));
    });

    test('waste categories map contains garbage pile and overflowing bin', () {
      final cats = ReportCategories.wasteCategories;
      expect(cats, contains(ReportCategories.garbagePile));
      expect(cats, contains(ReportCategories.overflowingBin));
    });
  });
}
