import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_theme.dart';
import 'package:urban_eye/firebase_options.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/repository/admin_repo_impl.dart';
import 'package:urban_eye/repository/field_worker_repo.dart';
import 'package:urban_eye/repository/field_worker_repo_impl.dart';
import 'package:urban_eye/repository/map_repo.dart';
import 'package:urban_eye/repository/map_repo_impl.dart';
import 'package:urban_eye/repository/missed_pickup_repo.dart';
import 'package:urban_eye/repository/missed_pickup_repo_impl.dart';
import 'package:urban_eye/repository/offender_repo.dart';
import 'package:urban_eye/repository/offender_repo_impl.dart';
import 'package:urban_eye/repository/permit_repo.dart';
import 'package:urban_eye/repository/permit_repo_impl.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/repository/report_repo_impl.dart';
import 'package:urban_eye/repository/staff_repo.dart';
import 'package:urban_eye/repository/staff_repo_impl.dart';
import 'package:urban_eye/repository/user_repo.dart';
import 'package:urban_eye/repository/user_repo_impl.dart';
import 'package:urban_eye/services/local_notification_service.dart';
import 'package:urban_eye/services/navigation_service.dart';
import 'package:urban_eye/services/push_notification_service.dart';
import 'package:urban_eye/view/splash_screen.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';
import 'package:urban_eye/viewmodel/language_view_model.dart';
import 'package:urban_eye/viewmodel/map_view_model.dart';
import 'package:urban_eye/viewmodel/missed_pickup_view_model.dart';
import 'package:urban_eye/viewmodel/offender_view_model.dart';
import 'package:urban_eye/viewmodel/permit_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await LocalNotificationService.init();
  await AppLanguage.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<LanguageViewModel>(
          create: (_) => LanguageViewModel(),
        ),
        Provider<UserRepo>(create: (_) => UserRepoImpl()),
        ChangeNotifierProvider<UserViewModel>(
          create: (context) =>
              UserViewModel(userRepo: context.read<UserRepo>()),
        ),
        Provider<ReportRepo>(create: (_) => ReportRepoImpl()),
        ChangeNotifierProvider<ReportViewModel>(
          create: (context) =>
              ReportViewModel(reportRepo: context.read<ReportRepo>()),
        ),
        Provider<AdminRepo>(create: (_) => AdminRepoImpl()),
        ChangeNotifierProvider<AdminViewModel>(
          create: (context) =>
              AdminViewModel(adminRepo: context.read<AdminRepo>()),
        ),
        ChangeNotifierProvider<SuperAdminViewModel>(
          create: (context) =>
              SuperAdminViewModel(adminRepo: context.read<AdminRepo>()),
        ),
        Provider<StaffRepo>(create: (_) => StaffRepoImpl()),
        ChangeNotifierProvider<StaffViewModel>(
          create: (context) =>
              StaffViewModel(staffRepo: context.read<StaffRepo>()),
        ),
        Provider<MissedPickupRepo>(create: (_) => MissedPickupRepoImpl()),
        ChangeNotifierProvider<MissedPickupViewModel>(
          create: (context) => MissedPickupViewModel(
            missedPickupRepo: context.read<MissedPickupRepo>(),
          ),
        ),
        Provider<OffenderRepo>(create: (_) => OffenderRepoImpl()),
        ChangeNotifierProvider<OffenderViewModel>(
          create: (context) =>
              OffenderViewModel(offenderRepo: context.read<OffenderRepo>()),
        ),
        Provider<PermitRepo>(create: (_) => PermitRepoImpl()),
        ChangeNotifierProvider<PermitViewModel>(
          create: (context) =>
              PermitViewModel(permitRepo: context.read<PermitRepo>()),
        ),
        Provider<MapRepo>(create: (_) => MapRepoImpl()),
        ChangeNotifierProvider<MapViewModel>(
          create: (context) => MapViewModel(mapRepo: context.read<MapRepo>()),
        ),
        Provider<FieldWorkerRepo>(create: (_) => FieldWorkerRepoImpl()),
        ChangeNotifierProvider<FieldWorkerViewModel>(
          create: (context) => FieldWorkerViewModel(
            fieldWorkerRepo: context.read<FieldWorkerRepo>(),
          ),
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        title: 'UrbanEye AI',
        theme: buildAppTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
