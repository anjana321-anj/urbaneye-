import 'package:flutter/material.dart';
import 'package:urban_eye/constants/sort_by.dart';
import 'package:urban_eye/model/report_model.dart';

/// What makes one department dashboard different from another.
/// Each department file in view/admin/dashboards/ builds one of these.
class DashboardConfig {
  final String department; // category key
  final String title;
  final String typeFilterLabel; // "Violation type", "Waste type", ...
  final List<String> typeOptions;
  final List<SortBy> sortOptions;
  final bool urgentOnTop; // US-41
  final bool highlightDangerous; // US-37
  final bool hideConfidentialReporter; // US-47
  final List<Widget> Function(ReportModel report) extraInfo;
  final List<Widget> Function(BuildContext context) appBarActions;

  const DashboardConfig({
    required this.department,
    required this.title,
    required this.typeFilterLabel,
    required this.typeOptions,
    this.sortOptions = const [SortBy.priority, SortBy.newest],
    this.urgentOnTop = false,
    this.highlightDangerous = false,
    this.hideConfidentialReporter = false,
    required this.extraInfo,
    required this.appBarActions,
  });
}

List<Widget> noExtraInfo(ReportModel report) => const [];

List<Widget> noActions(BuildContext context) => const [];
