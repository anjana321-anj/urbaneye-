import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/viewmodel/comment_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Text box + "Post as Anonymous Citizen" chip + send button (US-59).
class CommentInputBar extends StatefulWidget {
  final ReportModel report;

  const CommentInputBar({super.key, required this.report});

  @override
  State<CommentInputBar> createState() => _CommentInputBarState();
}

class _CommentInputBarState extends State<CommentInputBar> {
  final TextEditingController commentController = TextEditingController();

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  Future<void> _send(CommentViewModel vm) async {
    final user = context.read<UserViewModel>().currentUser;
    if (user == null) return;
    final ok = await vm.addComment(widget.report, user, commentController.text);
    if (ok) {
      commentController.clear();
      if (mounted) FocusScope.of(context).unfocus();
    } else {
      Fluttertoast.showToast(msg: tr(vm.error ?? "Could not post"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CommentViewModel>();

    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilterChip(
              avatar: const Icon(Icons.visibility_off_outlined, size: 16),
              label: const TText("Post as Anonymous Citizen"),
              selected: vm.anonymous,
              onSelected: vm.setAnonymous,
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: commentController,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 500,
                    decoration: InputDecoration(
                      hintText: tr("Write a comment..."),
                      counterText: "",
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.filled(
                  onPressed: vm.loading ? null : () => _send(vm),
                  icon: vm.loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
