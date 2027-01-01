import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';

/// US-73: bottom bar shown while reports are selected.
class BulkAssignBar extends StatelessWidget {
  final int count;
  final bool loading;
  final VoidCallback onAssign;

  const BulkAssignBar({
    super.key,
    required this.count,
    required this.loading,
    required this.onAssign,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: PrimaryButton(
          label: "${tr("Assign")} $count ${tr("to a field worker")}",
          icon: Icons.engineering_outlined,
          loading: loading,
          onPressed: onAssign,
        ),
      ),
    );
  }
}
