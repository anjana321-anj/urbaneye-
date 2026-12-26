import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-11: large tracking ID that copies itself when tapped.
class TrackingIdBox extends StatelessWidget {
  final String trackingId;

  const TrackingIdBox({super.key, required this.trackingId});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const TText("Your tracking ID", style: TextStyle(color: AppColors.textGrey)),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Clipboard.setData(ClipboardData(text: trackingId));
            Fluttertoast.showToast(msg: tr("Tracking ID copied"));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trackingId,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.copy, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
