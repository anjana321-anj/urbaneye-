import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/offline/pending_uploads_screen.dart';
import 'package:urban_eye/viewmodel/offline_view_model.dart';

/// US-10: "2 reports waiting to upload" - shown on My Reports.
class PendingUploadsBanner extends StatelessWidget {
  const PendingUploadsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OfflineViewModel>();
    final count = vm.pending.length;
    if (count == 0) return const SizedBox.shrink();

    return Card(
      color: AppColors.warning.withValues(alpha: 0.08),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: vm.syncing
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : const Icon(Icons.cloud_upload_outlined, color: AppColors.warning),
        title: Text("$count ${tr("report(s) pending upload")}"),
        subtitle: Text(
          vm.syncing
              ? tr("Uploading now...")
              : (vm.online
                  ? tr("Tap to upload now")
                  : tr("Will upload automatically when internet returns")),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PendingUploadsScreen()),
        ),
      ),
    );
  }
}
