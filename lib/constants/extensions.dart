import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/constants/report_status.dart';

String tr(String text) => text;

extension StringTranslateExt on String {
  String tr() => this;
}

extension ReportModelExt on ReportModel {
  String? get coverImage =>
      mediaType == 'photo' && mediaUrls.isNotEmpty ? mediaUrls.first : null;
  bool get isOpen => ReportStatus.open.contains(status);
}

class ReportStatusHelpers {
  static Color color(String status) {
    switch (status) {
      case ReportStatus.resolved:
        return Colors.green;
      case ReportStatus.rejected:
        return Colors.red;
      case ReportStatus.inProgress:
        return Colors.orange;
      case ReportStatus.reopened:
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  static List<String> get timelineStages => [
        ReportStatus.submitted,
        ReportStatus.verified,
        ReportStatus.inProgress,
        ReportStatus.resolved,
      ];
}
