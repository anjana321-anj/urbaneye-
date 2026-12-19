import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/schedule/edit_ward_schedule_screen.dart';
import 'package:urban_eye/view/schedule/widgets/ward_schedule_tile.dart';
import 'package:urban_eye/viewmodel/schedule_view_model.dart';

/// US-25.2: Waste Admin sees all 32 wards and edits their schedules.
class ManageScheduleScreen extends StatefulWidget {
  const ManageScheduleScreen({super.key});

  @override
  State<ManageScheduleScreen> createState() => _ManageScheduleScreenState();
}

class _ManageScheduleScreenState extends State<ManageScheduleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<ScheduleViewModel>().getAllSchedules(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ScheduleViewModel>();
    final byWard = {for (final s in vm.all) s.ward: s};

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.waste,
      child: Scaffold(
        appBar: AppBar(title: const TText("Collection schedules")),
        body: vm.loading && vm.all.isEmpty
            ? const ListTileShimmer(count: 8)
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: AppRules.totalWards,
                itemBuilder: (context, index) {
                  final ward = index + 1;
                  return WardScheduleTile(
                    ward: ward,
                    schedule: byWard[ward],
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => EditWardScheduleScreen(
                          ward: ward,
                          existing: byWard[ward],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
