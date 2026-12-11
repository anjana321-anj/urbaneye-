import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_theme.dart';
import 'package:urban_eye/firebase_options.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/repository/admin_repo_impl.dart';
import 'package:urban_eye/repository/auth_repo.dart';
import 'package:urban_eye/repository/auth_repo_impl.dart';
import 'package:urban_eye/repository/feed_repo.dart';
import 'package:urban_eye/repository/feed_repo_impl.dart';
import 'package:urban_eye/repository/field_worker_repo.dart';
import 'package:urban_eye/repository/field_worker_repo_impl.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/notification_repo_impl.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/repository/report_repo_impl.dart';
import 'package:urban_eye/repository/routing_repo.dart';
import 'package:urban_eye/repository/routing_repo_impl.dart';
import 'package:urban_eye/repository/schedule_repo.dart';
import 'package:urban_eye/repository/schedule_repo_impl.dart';
import 'package:urban_eye/repository/staff_repo.dart';
import 'package:urban_eye/repository/staff_repo_impl.dart';
import 'package:urban_eye/services/local_notification_service.dart';
import 'package:urban_eye/services/navigation_service.dart';
import 'package:urban_eye/services/push_notification_service.dart';
import 'package:urban_eye/view/splash/splash_screen.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/auth_view_model.dart';
import 'package:urban_eye/viewmodel/feed_view_model.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';
import 'package:urban_eye/viewmodel/notification_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await LocalNotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ---------------- Repositories ----------------
        Provider<NotificationRepo>(create: (_) => NotificationRepoImpl()),
        Provider<AuthRepo>(create: (_) => AuthRepoImpl()),
        Provider<RoutingRepo>(
          create: (context) => RoutingRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
        Provider<ReportRepo>(
          create: (context) =>
              ReportRepoImpl(routingRepo: context.read<RoutingRepo>()),
        ),
        Provider<FeedRepo>(create: (_) => FeedRepoImpl()),
        Provider<AdminRepo>(
          create: (context) => AdminRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
        Provider<StaffRepo>(create: (_) => StaffRepoImpl()),
        Provider<ScheduleRepo>(create: (_) => ScheduleRepoImpl()),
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
              ReportViewModel(reportRepo: context.read<ReportRepo>()),
        ),
        ChangeNotifierProvider<FeedViewModel>(
          create: (context) =>
              FeedViewModel(feedRepo: context.read<FeedRepo>()),
        ),
        ChangeNotifierProvider<AdminViewModel>(
          create: (context) =>
              AdminViewModel(adminRepo: context.read<AdminRepo>()),
        ),
        ChangeNotifierProvider<SuperAdminViewModel>(
          create: (context) =>
              SuperAdminViewModel(adminRepo: context.read<AdminRepo>()),
        ),
        ChangeNotifierProvider<StaffViewModel>(
          create: (context) =>
              StaffViewModel(staffRepo: context.read<StaffRepo>()),
        ),
        ChangeNotifierProvider<ScheduleViewModel>(
          create: (context) =>
              ScheduleViewModel(scheduleRepo: context.read<ScheduleRepo>()),
        ),
        ChangeNotifierProvider<FieldWorkerViewModel>(
          create: (context) => FieldWorkerViewModel(
            fieldWorkerRepo: context.read<FieldWorkerRepo>(),
          ),
        ),
        ChangeNotifierProvider<NotificationViewModel>(
          create: (context) => NotificationViewModel(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'Urban Eye',
        theme: buildAppTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}



