import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/app_widgets.dart';

/// Shows the report photos (swipe) or the video, plus the before / after
/// pair once a field worker uploaded the after photo (US-71).
class MediaGallery extends StatefulWidget {
  final ReportModel report;

  const MediaGallery({super.key, required this.report});

  @override
  State<MediaGallery> createState() => _MediaGalleryState();
}

class _MediaGalleryState extends State<MediaGallery> {
  int page = 0;

  @override
  Widget build(BuildContext context) {
    final report = widget.report;

    if (report.afterPhotoUrl != null && report.mediaType == 'photo') {
      return Row(
        children: [
          Expanded(child: _labelled("Before", report.coverImage)),
          const SizedBox(width: 8),
          Expanded(child: _labelled("After", report.afterPhotoUrl)),
        ],
      );
    }

    if (report.mediaType == 'video' && report.mediaUrls.isNotEmpty) {
      return InkWell(
        onTap: () => launchUrl(Uri.parse(report.mediaUrls.first),
            mode: LaunchMode.externalApplication),
        child: Container(
          height: 220,
          decoration: BoxDecoration(
            color: Colors.black87,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_circle_fill, color: Colors.white, size: 56),
                SizedBox(height: 6),
                Text("Play video", style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      );
    }

    if (report.mediaUrls.isEmpty) {
      return NetImage(null, height: 220, radius: BorderRadius.circular(14));
    }

    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            itemCount: report.mediaUrls.length,
            onPageChanged: (i) => setState(() => page = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: NetImage(
                report.mediaUrls[i],
                height: 240,
                width: double.infinity,
                radius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        if (report.mediaUrls.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < report.mediaUrls.length; i++)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 7,
                    width: i == page ? 18 : 7,
                    decoration: BoxDecoration(
                      color: i == page ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _labelled(String label, String? url) {
    return Stack(
      children: [
        NetImage(url,
            height: 200, width: double.infinity, radius: BorderRadius.circular(12)),
        Positioned(
          left: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: label == "After" ? AppColors.success : AppColors.danger,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(label,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }
}
