import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/common/widgets/app_text_field.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/spam_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-04.3: Super Admin blocks or unblocks an account.
Future<void> showBlockAccountSheet(BuildContext context, UserModel user) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => BlockAccountSheet(user: user),
  );
}

class BlockAccountSheet extends StatefulWidget {
  final UserModel user;

  const BlockAccountSheet({super.key, required this.user});

  @override
  State<BlockAccountSheet> createState() => _BlockAccountSheetState();
}

class _BlockAccountSheetState extends State<BlockAccountSheet> {
  final TextEditingController reasonController = TextEditingController();

  @override
  void dispose() {
    reasonController.dispose();
    super.dispose();
  }

  Future<void> _set(SpamViewModel vm, bool block) async {
    final admin = context.read<UserViewModel>().currentUser!;
    final ok = await vm.setBlocked(widget.user, block, reasonController.text, admin);
    if (!mounted) return;
    Fluttertoast.showToast(
      msg: ok
          ? tr(block ? "Account blocked" : "Account unblocked")
          : tr(vm.error ?? "Failed"),
    );
    if (ok) Navigator.pop(context);
  }

  Future<void> _clearFlag(SpamViewModel vm) async {
    final ok = await vm.clearFlag(widget.user);
    if (!mounted) return;
    Fluttertoast.showToast(msg: ok ? tr("Flag removed") : tr(vm.error ?? "Failed"));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SpamViewModel>();
    final user = widget.user;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(user.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(user.email, style: const TextStyle(color: AppColors.textGrey)),
          const SizedBox(height: 8),
          Text("${tr("Reports rejected as fake")}: ${user.fakeCount}"),
          if (user.isBlocked && user.blockReason != null)
            Text("${tr("Blocked because")}: ${user.blockReason}"),
          const SizedBox(height: 16),
          if (!user.isBlocked) ...[
            AppTextField(
              controller: reasonController,
              label: "Reason for blocking",
              hint: "e.g. Repeated fake reports",
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: "Block account",
              icon: Icons.block,
              color: AppColors.danger,
              loading: vm.loading,
              onPressed: () => _set(vm, true),
            ),
            if (user.flaggedForReview)
              TextButton(
                onPressed: () => _clearFlag(vm),
                child: const TText("Reviewed - keep the account active"),
              ),
          ] else
            PrimaryButton(
              label: "Unblock account",
              icon: Icons.lock_open,
              loading: vm.loading,
              onPressed: () => _set(vm, false),
            ),
        ],
      ),
    );
  }
}
