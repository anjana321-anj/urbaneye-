import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/offline_view_model.dart';

/// US-10: yellow strip on the report form when the phone is offline.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<OfflineViewModel>().online;
    if (online) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off, color: AppColors.warning),
          SizedBox(width: 10),
          Expanded(
            child: TText(
              "You are offline. The report will be saved on your phone and uploaded automatically when internet returns.",
              style: TextStyle(fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
