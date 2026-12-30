import 'package:flutter/material.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/net_image.dart';

/// Square preview of a report: first photo, or a play icon for videos.
class ReportThumbnail extends StatelessWidget {
  final ReportModel report;
  final IconData icon;
  final double size;

  const ReportThumbnail({
    super.key,
    required this.report,
    required this.icon,
    this.size = 84,
  });

  @override
  Widget build(BuildContext context) {
    if (report.mediaType == 'video') {
      return Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: Colors.black87,
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.play_circle_outline, color: Colors.white, size: 36),
      );
    }
    return NetImage(
      report.coverImage,
      height: size,
      width: size,
      radius: BorderRadius.circular(10),
      fallbackIcon: icon,
    );
  }
}
