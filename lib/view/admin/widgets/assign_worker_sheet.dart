import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/user_model.dart';

/// Lets an admin pick one field worker (US-22.2 assign, US-73 bulk assign).
Future<UserModel?> pickWorker(BuildContext context, List<UserModel> workers) async {
  if (workers.isEmpty) {
    Fluttertoast.showToast(msg: tr("No active field workers in this department. Add one first."));
    return null;
  }
  return showModalBottomSheet<UserModel>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: TText(
              "Assign to field worker",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final worker in workers)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                      child: const Icon(Icons.engineering_outlined, color: AppColors.primary),
                    ),
                    title: Text(worker.name),
                    subtitle: Text(
                      worker.wards.isEmpty ? tr("All wards") : "${tr("Wards")} ${worker.wards.join(', ')}",
                    ),
                    onTap: () => Navigator.pop(context, worker),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
