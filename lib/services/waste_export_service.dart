import 'package:urban_eye/model/report_model.dart';

/// US-33: Formats waste reports into CSV format for municipal data export.
class WasteExportService {
  static String generateCsvSummary(List<ReportModel> reports) {
    final buffer = StringBuffer();
    buffer.writeln('Report ID,Ward,Category,Status,Upvotes,Created At');
    for (final r in reports) {
      final dateStr = r.createdAt.toIso8601String();
      buffer.writeln('${r.id},${r.ward},"${r.category}",${r.status},${r.upvoteCount},$dateStr');
    }
    return buffer.toString();
  }
}
