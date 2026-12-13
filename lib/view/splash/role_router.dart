import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/model/user_model.dart';
import 'package:urban_eye/services/push_notification_service.dart';
import 'package:urban_eye/view/admin/dept_admin_home_screen.dart';
import 'package:urban_eye/view/authentication/phone_login_screen.dart';
import 'package:urban_eye/view/authentication/profile_setup_screen.dart';
import 'package:urban_eye/view/citizen/citizen_home_screen.dart';
import 'package:urban_eye/view/field_worker/field_worker_home_screen.dart';
import 'package:urban_eye/view/super_admin/super_admin_home_screen.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';

/// US-02.2: after login, each role is taken to its own home screen.
class RoleRouter {
  static Widget homeFor(UserModel user) {
    switch (user.role) {
      case Roles.superAdmin:
        return const SuperAdminHomeScreen();
      case Roles.deptAdmin:
        return const DeptAdminHomeScreen();
      case Roles.fieldWorker:
        return const FieldWorkerHomeScreen();
      default:
        return const CitizenHomeScreen();
    }
  }

  /// Decides where to go after the splash screen or a successful login.
  static Future<void> goNext(BuildContext context) async {
    final auth = context.read<AuthViewModel>();
    final user = auth.currentUser;

    Widget next;
    if (auth.isNewUser) {
      next = const ProfileSetupScreen();
    } else if (user == null) {
      next = const PhoneLoginScreen();
    } else {
      next = homeFor(user);
      // US-63 push token + US-26 reminders (do not block navigation)
      PushNotificationService.init(user.id).catchError((_) {});
      if (user.isCitizen) {
        context.read<ScheduleViewModel>().syncReminders(user.homeWard);
      }
    }

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => next),
      (route) => false,
    );
  }

  static Future<void> logout(BuildContext context) async {
    await context.read<AuthViewModel>().logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PhoneLoginScreen()),
      (route) => false,
    );
  }
}
