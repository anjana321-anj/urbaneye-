import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/view/common/access_denied_screen.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-02.3: a user cannot open pages of another role.
/// Wrap any role-only screen: RoleGuard(allowed: [Roles.deptAdmin], child: ...)
/// (firestore.rules protect the data side as well.)
class RoleGuard extends StatelessWidget {
  final List<String> allowed;
  final String? department; // US-02.4 admins only see their own department
  final Widget child;

  const RoleGuard({
    super.key,
    required this.allowed,
    required this.child,
    this.department,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserViewModel>().currentUser;
    if (user == null) return const Scaffold(); // logging out
    final roleOk = allowed.contains(user.role);
    final departmentOk = department == null ||
        user.isSuperAdmin ||
        user.department == department;

    if (roleOk && departmentOk) return child;
    return const AccessDeniedScreen();
  }
}
