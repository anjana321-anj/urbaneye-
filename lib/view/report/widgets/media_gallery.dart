import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/net_image.dart';
import 'package:urban_eye/view/report/widgets/before_after_view.dart';
import 'package:urban_eye/view/report/widgets/page_dots.dart';

/// Report photos (swipe), the video, or before / after once a field
/// worker uploaded the after photo (US-71).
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
      return BeforeAfterView(
        beforeUrl: report.coverImage,
        afterUrl: report.afterPhotoUrl,
      );
    }

    if (report.mediaType == 'video' && report.mediaUrls.isNotEmpty) {
      return InkWell(
        onTap: () => launchUrl(
          Uri.parse(report.mediaUrls.first),
          mode: LaunchMode.externalApplication,
        ),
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
                TText("Play video", style: TextStyle(color: Colors.white)),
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
            onPageChanged: (index) => setState(() => page = index),
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: NetImage(
                report.mediaUrls[index],
                height: 240,
                width: double.infinity,
                radius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        if (report.mediaUrls.length > 1)
          PageDots(count: report.mediaUrls.length, current: page),
      ],
    );
  }
}
