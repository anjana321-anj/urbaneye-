import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/pending_report.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/offline/widgets/pending_upload_card.dart';
import 'package:urban_eye/viewmodel/offline_view_model.dart';

/// Sprint 6 - US-10 Offline report saving with auto-sync.
/// Reports saved on the phone while offline. They upload by themselves
/// when internet returns; "Upload now" tries straight away.
class PendingUploadsScreen extends StatefulWidget {
  const PendingUploadsScreen({super.key});

  @override
  State<PendingUploadsScreen> createState() => _PendingUploadsScreenState();
}

class _PendingUploadsScreenState extends State<PendingUploadsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<OfflineViewModel>().loadPending(),
    );
  }

  Future<void> _uploadNow(OfflineViewModel vm) async {
    if (!await vm.isOnline()) {
      Fluttertoast.showToast(msg: tr("Still offline. We will upload when internet returns."));
      return;
    }
    await vm.syncNow();
  }

  Future<void> _delete(OfflineViewModel vm, PendingReport item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const TText("Delete saved report?"),
        content: const TText("It has not been uploaded. This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const TText("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const TText("Delete", style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (yes == true) await vm.deletePending(item);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OfflineViewModel>();

    return Scaffold(
      appBar: AppBar(title: const TText("Pending uploads")),
      body: vm.pending.isEmpty
          ? const EmptyState(
              icon: Icons.cloud_done_outlined,
              title: "Everything is uploaded",
              message: "Reports you make without internet are kept here until they upload.",
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Icon(
                      vm.online ? Icons.wifi : Icons.wifi_off,
                      color: vm.online ? AppColors.success : AppColors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TText(
                        vm.online
                            ? "Online - reports upload automatically"
                            : "Offline - reports will upload when internet returns",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final item in vm.pending)
                  PendingUploadCard(item: item, onDelete: () => _delete(vm, item)),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: "Upload now",
                  icon: Icons.cloud_upload_outlined,
                  loading: vm.syncing,
                  onPressed: () => _uploadNow(vm),
                ),
              ],
            ),
    );
  }
}
