import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:urban_eye/model/staff_model.dart';

/// US-66: choose the admin who takes over the open reports.
Future<StaffModel?> pickReplacementAdmin(
  BuildContext context,
  StaffModel oldAdmin,
  List<StaffModel> all,
) async {
  final candidates = all
      .where((s) =>
          s.email != oldAdmin.email &&
          s.department == oldAdmin.department &&
          s.isActive)
      .toList();
  if (candidates.isEmpty) {
    Fluttertoast.showToast(msg: tr("Add the replacement admin first"));
    return null;
  }
  return showDialog<StaffModel>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text("Replace ${oldAdmin.name} with"),
      children: [
        for (final c in candidates)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, c),
            child: Text("${c.name} (${c.email})"),
          ),
      ],
    ),
  );
}
