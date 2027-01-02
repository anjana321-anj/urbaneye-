import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/view/admin/dept_admin_home_screen.dart';
import 'package:urban_eye/view/authentication/login_screen.dart';
import 'package:urban_eye/view/field_worker/field_worker_home_screen.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// US-02.2: after login each role is taken to its own home screen.
class RoleRouter {
  static Widget homeFor(UserModel user) {
    switch (user.role) {
      case Roles.deptAdmin:
      case Roles.superAdmin:
        return const DeptAdminHomeScreen();
      case Roles.fieldWorker:
        return const FieldWorkerHomeScreen();
      default:
        return const LoginScreen(); // citizen default
    }
  }

  /// Opens the home of the logged-in role, or the login screen.
  static Future<void> goNext(BuildContext context) async {
    final user = context.read<UserViewModel>().currentUser;

    Widget next;
    if (user == null) {
      next = const LoginScreen();
    } else {
      next = homeFor(user);
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => next),
      (route) => false,
    );
  }

  static Future<void> logout(BuildContext context) async {
    await context.read<UserViewModel>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }
}
