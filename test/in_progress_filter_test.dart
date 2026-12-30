import 'package:flutter_test/flutter_test.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/constants/report_status.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/viewmodel/report_filter.dart';

void main() {
  test('US-15 In Progress card shows every status it counts', () {
    ReportModel report(String status) => ReportModel(
          id: status,
          trackingId: status,
          category: Categories.parking,
          subCategory: 'Car',
          description: '',
          mediaUrls: const [],
          mediaType: 'photo',
          latitude: 27.7,
          longitude: 85.3,
          address: '',
          ward: 1,
          reporterId: 'u',
          reporterName: 'u',
          status: status,
          capturedAt: DateTime(2026),
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );
    final all = [...ReportStatus.active, 'submitted', 'resolved', 'rejected']
        .map(report)
        .toList();
    final filter = ReportFilter()..showActive();
    expect(filter.isEmpty, isFalse);
    expect(filter.apply(all).map((r) => r.id).toSet(), ReportStatus.active.toSet());
    filter.showStatus(ReportStatus.resolved);
    expect(filter.apply(all).map((r) => r.id), ['resolved']);
    filter.clear();
    expect(filter.apply(all).length, all.length);
  });
}
