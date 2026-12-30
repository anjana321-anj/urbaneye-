import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/notification/notification_screen.dart';
import 'package:urban_eye/view/points/my_points_screen.dart';
import 'package:urban_eye/view/points/widgets/points_summary_card.dart';
import 'package:urban_eye/view/profile/widgets/edit_profile_dialog.dart';
import 'package:urban_eye/view/profile/widgets/language_setting_tile.dart';
import 'package:urban_eye/view/profile/widgets/profile_header_card.dart';
import 'package:urban_eye/view/profile/widgets/profile_menu_tile.dart';
import 'package:urban_eye/view/profile/widgets/reminder_setting_tile.dart';
import 'package:urban_eye/view/report/track_report_screen.dart';
import 'package:urban_eye/view/role_router.dart';
import 'package:urban_eye/viewmodel/points_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Profile + settings for every role.
/// US-03: language setting.
/// US-26.3: citizens can turn the collection reminder on or off.
/// US-60 (Sprint 7): civic points and badges for citizens.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserViewModel>().currentUser;
    if (user == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(title: const TText("Profile")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfileHeaderCard(
            user: user,
            onEdit: user.isCitizen ? () => showEditProfileDialog(context) : null,
          ),
          // US-60 civic points and badges (Sprint 7)
          if (user.isCitizen)
            PointsSummaryCard(
              points: context.watch<PointsViewModel>().points > user.points
                  ? context.watch<PointsViewModel>().points
                  : user.points,
              onTap: () => _open(context, const MyPointsScreen()),
            ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                const LanguageSettingTile(), // US-03
                if (user.isCitizen) const ReminderSettingTile(),
                ProfileMenuTile(
                  icon: Icons.notifications_none,
                  title: "Notifications",
                  onTap: () => _open(context, const NotificationScreen()),
                ),
                ProfileMenuTile(
                  icon: Icons.qr_code_2,
                  title: "Track a report by ID",
                  onTap: () => _open(context, const TrackReportScreen()),
                ),
                ProfileMenuTile(
                  icon: Icons.logout,
                  title: "Log out",
                  color: AppColors.danger,
                  showArrow: false,
                  onTap: () => RoleRouter.logout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
