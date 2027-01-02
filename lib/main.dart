import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_theme.dart';
import 'package:urban_eye/firebase_options.dart';
import 'package:urban_eye/repository/admin_repo.dart';
import 'package:urban_eye/repository/admin_repo_impl.dart';
import 'package:urban_eye/repository/comment_repo.dart';
import 'package:urban_eye/repository/comment_repo_impl.dart';
import 'package:urban_eye/repository/feed_repo.dart';
import 'package:urban_eye/repository/feed_repo_impl.dart';
import 'package:urban_eye/repository/field_worker_repo.dart';
import 'package:urban_eye/repository/field_worker_repo_impl.dart';
import 'package:urban_eye/repository/flood_area_repo.dart';
import 'package:urban_eye/repository/flood_area_repo_impl.dart';
import 'package:urban_eye/repository/map_repo.dart';
import 'package:urban_eye/repository/map_repo_impl.dart';
import 'package:urban_eye/repository/missed_pickup_repo.dart';
import 'package:urban_eye/repository/missed_pickup_repo_impl.dart';
import 'package:urban_eye/repository/notification_repo.dart';
import 'package:urban_eye/repository/notification_repo_impl.dart';
import 'package:urban_eye/repository/offender_repo.dart';
import 'package:urban_eye/repository/offender_repo_impl.dart';
import 'package:urban_eye/repository/offline_repo.dart';
import 'package:urban_eye/repository/offline_repo_impl.dart';
import 'package:urban_eye/repository/permit_repo.dart';
import 'package:urban_eye/repository/permit_repo_impl.dart';
import 'package:urban_eye/repository/pole_repo.dart';
import 'package:urban_eye/repository/pole_repo_impl.dart';
import 'package:urban_eye/repository/repeat_offender_repo.dart';
import 'package:urban_eye/repository/repeat_offender_repo_impl.dart';
import 'package:urban_eye/repository/report_repo.dart';
import 'package:urban_eye/repository/report_repo_impl.dart';
import 'package:urban_eye/repository/road_alert_repo.dart';
import 'package:urban_eye/repository/road_alert_repo_impl.dart';
import 'package:urban_eye/repository/routing_repo.dart';
import 'package:urban_eye/repository/routing_repo_impl.dart';
import 'package:urban_eye/repository/schedule_repo.dart';
import 'package:urban_eye/repository/schedule_repo_impl.dart';
import 'package:urban_eye/repository/sla_repo.dart';
import 'package:urban_eye/repository/sla_repo_impl.dart';
import 'package:urban_eye/repository/spam_repo.dart';
import 'package:urban_eye/repository/spam_repo_impl.dart';
import 'package:urban_eye/repository/staff_repo.dart';
import 'package:urban_eye/repository/staff_repo_impl.dart';
import 'package:urban_eye/repository/truck_repo.dart';
import 'package:urban_eye/repository/truck_repo_impl.dart';
import 'package:urban_eye/repository/user_repo.dart';
import 'package:urban_eye/repository/user_repo_impl.dart';
import 'package:urban_eye/services/local_notification_service.dart';
import 'package:urban_eye/services/navigation_service.dart';
import 'package:urban_eye/services/push_notification_service.dart';
import 'package:urban_eye/view/splash_screen.dart';
import 'package:urban_eye/viewmodel/admin_view_model.dart';
import 'package:urban_eye/viewmodel/comment_view_model.dart';
import 'package:urban_eye/viewmodel/feed_view_model.dart';
import 'package:urban_eye/viewmodel/field_worker_view_model.dart';
import 'package:urban_eye/viewmodel/flood_area_view_model.dart';
import 'package:urban_eye/viewmodel/language_view_model.dart';
import 'package:urban_eye/viewmodel/map_view_model.dart';
import 'package:urban_eye/viewmodel/missed_pickup_view_model.dart';
import 'package:urban_eye/viewmodel/notification_view_model.dart';
import 'package:urban_eye/viewmodel/offender_view_model.dart';
import 'package:urban_eye/viewmodel/offline_view_model.dart';
import 'package:urban_eye/viewmodel/permit_view_model.dart';
import 'package:urban_eye/viewmodel/pole_view_model.dart';
import 'package:urban_eye/viewmodel/repeat_offender_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/road_alert_view_model.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';
import 'package:urban_eye/viewmodel/sla_view_model.dart';
import 'package:urban_eye/viewmodel/spam_view_model.dart';
import 'package:urban_eye/viewmodel/staff_view_model.dart';
import 'package:urban_eye/viewmodel/super_admin_view_model.dart';
import 'package:urban_eye/viewmodel/truck_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await LocalNotificationService.init();
  await AppLanguage.load(); // US-03 remembered language
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // ---------- language (US-03) ----------
        ChangeNotifierProvider<LanguageViewModel>(
          create: (_) => LanguageViewModel(),
        ),

        // ---------- user / authentication ----------
        Provider<UserRepo>(create: (_) => UserRepoImpl()),
        ChangeNotifierProvider<UserViewModel>(
          create: (context) =>
              UserViewModel(userRepo: context.read<UserRepo>()),
        ),

        // ---------- notifications ----------
        Provider<NotificationRepo>(create: (_) => NotificationRepoImpl()),
        ChangeNotifierProvider<NotificationViewModel>(
          create: (context) => NotificationViewModel(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),

        // ---------- spam and abuse protection (US-04) ----------
        Provider<SpamRepo>(
          create: (context) =>
              SpamRepoImpl(notificationRepo: context.read<NotificationRepo>()),
        ),
        ChangeNotifierProvider<SpamViewModel>(
          create: (context) => SpamViewModel(spamRepo: context.read<SpamRepo>()),
        ),

        // ---------- SLA deadlines and escalation (US-72) ----------
        Provider<SlaRepo>(create: (_) => SlaRepoImpl()),
        ChangeNotifierProvider<SlaViewModel>(
          create: (context) => SlaViewModel(slaRepo: context.read<SlaRepo>()),
        ),

        // ---------- reporting (routing is used by the report repo) ----------
        Provider<RoutingRepo>(
          create: (context) => RoutingRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
        Provider<ReportRepo>(
          create: (context) => ReportRepoImpl(
            routingRepo: context.read<RoutingRepo>(),
            notificationRepo: context.read<NotificationRepo>(),
            spamRepo: context.read<SpamRepo>(),
            slaRepo: context.read<SlaRepo>(),
          ),
        ),
        ChangeNotifierProvider<ReportViewModel>(
          create: (context) =>
              ReportViewModel(reportRepo: context.read<ReportRepo>()),
        ),

        // ---------- offline saving + auto-sync (US-10) ----------
        Provider<OfflineRepo>(create: (_) => OfflineRepoImpl()),
        ChangeNotifierProvider<OfflineViewModel>(
          create: (context) => OfflineViewModel(
            offlineRepo: context.read<OfflineRepo>(),
            reportRepo: context.read<ReportRepo>(),
          ),
        ),

        // ---------- public feed ----------
        Provider<FeedRepo>(create: (_) => FeedRepoImpl()),
        ChangeNotifierProvider<FeedViewModel>(
          create: (context) =>
              FeedViewModel(feedRepo: context.read<FeedRepo>()),
        ),

        // ---------- admin dashboards + super admin ----------
        Provider<AdminRepo>(
          create: (context) => AdminRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
            spamRepo: context.read<SpamRepo>(),
          ),
        ),
        ChangeNotifierProvider<AdminViewModel>(
          create: (context) =>
              AdminViewModel(adminRepo: context.read<AdminRepo>()),
        ),
        ChangeNotifierProvider<SuperAdminViewModel>(
          create: (context) =>
              SuperAdminViewModel(adminRepo: context.read<AdminRepo>()),
        ),

        // ---------- staff management ----------
        Provider<StaffRepo>(create: (_) => StaffRepoImpl()),
        ChangeNotifierProvider<StaffViewModel>(
          create: (context) =>
              StaffViewModel(staffRepo: context.read<StaffRepo>()),
        ),

        // ---------- collection schedule ----------
        Provider<ScheduleRepo>(create: (_) => ScheduleRepoImpl()),
        ChangeNotifierProvider<ScheduleViewModel>(
          create: (context) =>
              ScheduleViewModel(scheduleRepo: context.read<ScheduleRepo>()),
        ),

        // ---------- comments (US-59) ----------
        Provider<CommentRepo>(
          create: (context) => CommentRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
        ChangeNotifierProvider<CommentViewModel>(
          create: (context) =>
              CommentViewModel(commentRepo: context.read<CommentRepo>()),
        ),

        // ---------- missed pickup complaint (US-29) ----------
        Provider<MissedPickupRepo>(
          create: (context) => MissedPickupRepoImpl(
            routingRepo: context.read<RoutingRepo>(),
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
        ChangeNotifierProvider<MissedPickupViewModel>(
          create: (context) => MissedPickupViewModel(
            missedPickupRepo: context.read<MissedPickupRepo>(),
          ),
        ),

        // ---------- repeat offenders (US-19) ----------
        Provider<OffenderRepo>(create: (_) => OffenderRepoImpl()),
        ChangeNotifierProvider<OffenderViewModel>(
          create: (context) =>
              OffenderViewModel(offenderRepo: context.read<OffenderRepo>()),
        ),

        // ---------- building permits (US-51) ----------
        Provider<PermitRepo>(create: (_) => PermitRepoImpl()),
        ChangeNotifierProvider<PermitViewModel>(
          create: (context) =>
              PermitViewModel(permitRepo: context.read<PermitRepo>()),
        ),

        // ---------- street light poles + QR (US-32) ----------
        Provider<PoleRepo>(create: (_) => PoleRepoImpl()),
        ChangeNotifierProvider<PoleViewModel>(
          create: (context) => PoleViewModel(poleRepo: context.read<PoleRepo>()),
        ),

        // ---------- flood-prone areas (US-45) ----------
        Provider<FloodAreaRepo>(create: (_) => FloodAreaRepoImpl()),
        ChangeNotifierProvider<FloodAreaViewModel>(
          create: (context) => FloodAreaViewModel(
            floodAreaRepo: context.read<FloodAreaRepo>(),
          ),
        ),

        // ---------- city map layers (US-40, US-44, US-45) ----------
        Provider<MapRepo>(create: (_) => MapRepoImpl()),
        ChangeNotifierProvider<MapViewModel>(
          create: (context) => MapViewModel(
            mapRepo: context.read<MapRepo>(),
            floodAreaRepo: context.read<FloodAreaRepo>(),
          ),
        ),

        // ---------- garbage trucks (US-27) ----------
        Provider<TruckRepo>(create: (_) => TruckRepoImpl()),
        ChangeNotifierProvider<TruckViewModel>(
          create: (context) =>
              TruckViewModel(truckRepo: context.read<TruckRepo>()),
        ),

        // ---------- repeat offender vehicles ----------
        Provider<RepeatOffenderRepo>(create: (_) => RepeatOffenderRepoImpl()),
        ChangeNotifierProvider<RepeatOffenderViewModel>(
          create: (context) =>
              RepeatOffenderViewModel(offenderRepo: context.read<RepeatOffenderRepo>()),
        ),

        // ---------- road closure and repair alerts ----------
        Provider<RoadAlertRepo>(create: (_) => RoadAlertRepoImpl()),
        ChangeNotifierProvider<RoadAlertViewModel>(
          create: (context) =>
              RoadAlertViewModel(roadAlertRepo: context.read<RoadAlertRepo>()),
        ),

        // ---------- field worker ----------
        Provider<FieldWorkerRepo>(
          create: (context) => FieldWorkerRepoImpl(
            notificationRepo: context.read<NotificationRepo>(),
          ),
        ),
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
