import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/comment_model.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/view/comments/widgets/comment_input_bar.dart';
import 'package:urban_eye/view/comments/widgets/comment_tile.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/viewmodel/comment_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 5 - US-59 Comments on reports
///  - logged-in users comment on published reports
///  - each comment shows the name or "Anonymous Citizen"
///  - admins of the department (and the Super Admin) can hide abusive ones
class CommentsScreen extends StatefulWidget {
  final ReportModel report;

  const CommentsScreen({super.key, required this.report});

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  late final Stream<List<CommentModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<CommentViewModel>().watchComments(widget.report.id);
  }

  Future<void> _toggleHidden(CommentModel comment) async {
    final vm = context.read<CommentViewModel>();
    final ok = await vm.setHidden(widget.report, comment, !comment.isHidden);
    Fluttertoast.showToast(
      msg: ok
          ? tr(comment.isHidden ? "Comment shown again" : "Comment hidden")
          : tr(vm.error ?? "Failed"),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserViewModel>().currentUser;
    final canModerate = user != null &&
        (user.isSuperAdmin ||
            (user.isDeptAdmin && widget.report.belongsTo(user.department)));

    return Scaffold(
      appBar: AppBar(title: Text("${tr("Comments")} · ${widget.report.trackingId}")),
      bottomNavigationBar: widget.report.isPublished && user != null
          ? CommentInputBar(report: widget.report)
          : null,
      body: StreamBuilder<List<CommentModel>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const ListTileShimmer(count: 5);
          final comments = snapshot.data!
              .where((c) => canModerate || !c.isHidden)
              .toList();
          if (comments.isEmpty) {
            return EmptyState(
              icon: Icons.chat_bubble_outline,
              title: "No comments yet",
              message: widget.report.isPublished
                  ? "Share more details or updates about this problem."
                  : "Comments open once the report is verified.",
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: comments.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) => CommentTile(
              comment: comments[index],
              isMine: comments[index].userId == user?.id,
              onToggleHidden:
                  canModerate ? () => _toggleHidden(comments[index]) : null,
            ),
          );
        },
      ),
    );
  }
}
