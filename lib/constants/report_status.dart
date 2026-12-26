import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';

/// Report life cycle used by the status timeline (US-12) and dashboards.
class ReportStatus {
  static const String submitted = "submitted";
  static const String verified = "verified";
  static const String assigned = "assigned";
  static const String inProgress = "in_progress";
  static const String resolved = "resolved";
  static const String rejected = "rejected";
  static const String withdrawn = "withdrawn"; // US-13
  static const String forwarded = "forwarded"; // US-21
  static const String merged = "merged"; // US-55
  static const String reopened = "reopened"; // US-62 (timeline event only)

  /// The five stages shown on the citizen timeline (US-12).
  static const List<String> timelineStages = [
    submitted,
    verified,
    assigned,
    inProgress,
    resolved,
  ];

  /// Statuses an admin can pick manually from the dashboard.
  static const List<String> adminSelectable = [
    submitted,
    verified,
    assigned,
    inProgress,
    resolved,
    rejected,
  ];

  /// Statuses that count as "open" work.
  static const List<String> open = [
    submitted,
    verified,
    assigned,
    inProgress,
    forwarded,
  ];

  /// Statuses counted by the "In Progress" dashboard card (US-15).
  static const List<String> active = [
    verified,
    assigned,
    inProgress,
    forwarded,
  ];

  /// Status name in the selected language (US-03).
  static String label(String status) => tr(_english(status));

  /// English name for notifications / emails saved in Firestore.
  static String englishLabel(String status) => _english(status);

  static String _english(String status) {
    switch (status) {
      case submitted:
        return "Submitted";
      case verified:
        return "Verified";
      case assigned:
        return "Assigned";
      case inProgress:
        return "In Progress";
      case resolved:
        return "Resolved";
      case rejected:
        return "Rejected";
      case withdrawn:
        return "Withdrawn";
      case forwarded:
        return "Forwarded";
      case merged:
        return "Merged";
      case reopened:
        return "Reopened";
      default:
        return status;
    }
  }

  static Color color(String status) {
    switch (status) {
      case submitted:
        return AppColors.info;
      case verified:
        return AppColors.purple;
      case assigned:
        return AppColors.warning;
      case inProgress:
        return const Color(0xFFEA580C);
      case resolved:
        return AppColors.success;
      case rejected:
        return AppColors.danger;
      case forwarded:
        return const Color(0xFF0891B2);
      case reopened:
        return AppColors.warning;
      default:
        return AppColors.textGrey;
    }
  }
}
