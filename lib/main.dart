import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_theme.dart';
import 'package:urban_eye/firebase_options.dart';
import 'package:urban_eye/repository/auth_repo.dart';
import 'package:urban_eye/repository/auth_repo_impl.dart';
import 'package:urban_eye/repository/field_worker_repo.dart';
import 'package:urban_eye/repository/field_worker_repo_impl.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/report_repo_impl.dart';
import 'package:urban_eye/repository/routing_repo.dart';
import 'package:urban_eye/repository/routing_repo_impl.dart';
import 'package:urban_eye/repository/staff_repo.dart';
import 'package:urban_eye/repository/staff_repo_impl.dart';
import 'package:urban_eye/view/splash/splash_screen.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ---------------- Repositories ----------------
        Provider<NotificationRepo>(create: (_) => DummyNotificationRepo()),
        Provider<AuthRepo>(create: (_) => AuthRepoImpl()),
        Provider<RoutingRepo>(
          create: (context) => RoutingRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
        Provider<ReportRepoImpl>(
          create: (context) =>
              ReportRepoImpl(routingRepo: context.read<RoutingRepo>()),
        ),
        Provider<StaffRepo>(create: (_) => StaffRepoImpl()),
        Provider<FieldWorkerRepo>(
          create: (context) => FieldWorkerRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),

        // ---------------- ViewModels ----------------
        ChangeNotifierProvider<AuthViewModel>(
          create: (context) =>
              AuthViewModel(authRepo: context.read<AuthRepo>()),
        ),
        ChangeNotifierProvider<ReportViewModel>(
          create: (context) =>
              ReportViewModel(reportRepo: context.read<ReportRepoImpl>()),
        ),
        ChangeNotifierProvider<StaffViewModel>(
          create: (context) =>
              StaffViewModel(staffRepo: context.read<StaffRepo>()),
        ),
        ChangeNotifierProvider<FieldWorkerViewModel>(
          create: (context) => FieldWorkerViewModel(
            fieldWorkerRepo: context.read<FieldWorkerRepo>(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Urban Eye',
        theme: buildAppTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}

/// Simple dummy notification repo so routing & field worker repos run cleanly
class DummyNotificationRepo implements NotificationRepo {
  @override
  Future<void> send({
    required String userId,
    required String title,
    required String body,
    String? reportId,
  }) async {}

  @override
  Future<void> sendToMany({
    required List<String> userIds,
    required String title,
    required String body,
    String? reportId,
  }) async {}
}
