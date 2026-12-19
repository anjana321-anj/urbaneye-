import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/report/widgets/severity_selector.dart';

/// Round marker on the city map.
/// Road reports are coloured by severity (US-40.1); waterlogging is blue.
class ReportMapMarker extends StatelessWidget {
  final ReportModel report;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const ReportMapMarker({
    super.key,
    required this.report,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  factory ReportMapMarker.road({
    required ReportModel report,
    required VoidCallback onTap,
  }) {
    return ReportMapMarker(
      report: report,
      color: SeveritySelector.colorOf(report.severity ?? "Minor"),
      icon: Icons.add_road,
      onTap: onTap,
    );
  }

  factory ReportMapMarker.water({
    required ReportModel report,
    required VoidCallback onTap,
  }) {
    return ReportMapMarker(
      report: report,
      color: AppColors.accent,
      icon: Icons.water,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}
