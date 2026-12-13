import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/net_image.dart';

/// Before photo (citizen) next to after photo (field worker).
class BeforeAfterView extends StatelessWidget {
  final String? beforeUrl;
  final String? afterUrl;

  const BeforeAfterView({super.key, required this.beforeUrl, required this.afterUrl});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _LabelledPhoto(label: "Before", url: beforeUrl, color: AppColors.danger)),
        const SizedBox(width: 8),
        Expanded(child: _LabelledPhoto(label: "After", url: afterUrl, color: AppColors.success)),
      ],
    );
  }
}

class _LabelledPhoto extends StatelessWidget {
  final String label;
  final String? url;
  final Color color;

  const _LabelledPhoto({required this.label, required this.url, required this.color});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        NetImage(url, height: 200, width: double.infinity, radius: BorderRadius.circular(12)),
        Positioned(
          left: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              label,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
