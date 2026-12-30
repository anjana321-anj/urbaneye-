import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/report_model.dart';
import 'package:urban_eye/services/local_notification_service.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/dashboard/home_screen.dart';
import 'package:urban_eye/view/dashboard/widgets/dashboard_nav_item.dart';
import 'package:urban_eye/view/my_reports/my_reports_screen.dart';
import 'package:urban_eye/view/profile/profile_screen.dart';
import 'package:urban_eye/view/report/select_category_screen.dart';
import 'package:urban_eye/view/schedule/collection_schedule_screen.dart';
import 'package:urban_eye/viewmodel/offline_view_model.dart';
import 'package:urban_eye/viewmodel/report_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Citizen dashboard (US-02.2): Home feed, My Reports, Report button,
/// Schedule, Profile.
/// Sprint 6 - US-10: starts the automatic upload of reports saved offline.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  PageController controller = PageController();
  late final OfflineViewModel offlineVm;

  @override
  void initState() {
    super.initState();
    // US-10.2: upload reports saved offline as soon as internet returns
    offlineVm = context.read<OfflineViewModel>();
    offlineVm.onUploaded = _onUploaded;
    final user = context.read<UserViewModel>().currentUser;
    if (user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => offlineVm.start(user));
    }
  }

  /// US-10.3: confirmation after each successful upload.
  void _onUploaded(ReportModel report) {
    final message = "${tr("Saved report uploaded")} - ${report.trackingId}";
    Fluttertoast.showToast(msg: message);
    LocalNotificationService.show(
      title: tr("Report uploaded"),
      body: message,
      reportId: report.id,
    );
    if (mounted) {
      final user = context.read<UserViewModel>().currentUser;
      if (user != null) context.read<ReportViewModel>().getMyReports(user.id);
    }
  }

  @override
  void dispose() {
    offlineVm.onUploaded = null;
    offlineVm.stop();
    controller.dispose();
    super.dispose();
  }

  void _onTap(int index) {
    setState(() {
      selectedIndex = index;
      controller.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.citizen],
      child: Scaffold(
        body: PageView(
          controller: controller,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => selectedIndex = index),
          children: const [
            HomeScreen(),
            MyReportsScreen(),
            CollectionScheduleScreen(),
            ProfileScreen(),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.accent,
          foregroundColor: Colors.white,
          shape: const CircleBorder(),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const SelectCategoryScreen()),
          ),
          child: const Icon(Icons.add_a_photo_outlined),
        ),
        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 6,
          color: Colors.white,
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              DashboardNavItem(
                icon: Icons.home_outlined,
                label: "Home",
                selected: selectedIndex == 0,
                onTap: () => _onTap(0),
              ),
              DashboardNavItem(
                icon: Icons.assignment_outlined,
                label: "My Reports",
                selected: selectedIndex == 1,
                onTap: () => _onTap(1),
              ),
              const Expanded(child: SizedBox()),
              DashboardNavItem(
                icon: Icons.calendar_month_outlined,
                label: "Schedule",
                selected: selectedIndex == 2,
                onTap: () => _onTap(2),
              ),
              DashboardNavItem(
                icon: Icons.person_outline,
                label: "Profile",
                selected: selectedIndex == 3,
                onTap: () => _onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
