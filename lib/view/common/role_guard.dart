import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';

/// US-02.3: a user cannot open pages of another role.
/// Wrap any role-only screen: RoleGuard(allowed: [Roles.deptAdmin], child: ...)
/// (Firestore rules in firestore.rules protect the data side as well.)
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
    final user = context.watch<AuthViewModel>().currentUser;
    final roleOk = user != null && allowed.contains(user.role);
    final departmentOk = department == null ||
        user?.isSuperAdmin == true ||
        user?.department == department;

    if (roleOk && departmentOk) return child;
    return const AccessDeniedScreen();
  }
}

class AccessDeniedScreen extends StatelessWidget {
  const AccessDeniedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 64, color: AppColors.danger),
              SizedBox(height: 12),
              Text("Access denied",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text(
                "Your role does not allow you to open this page.",
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
