import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/missed_pickup_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/missed_pickup/widgets/missed_pickup_tile.dart';
import 'package:urban_eye/view/missed_pickup/widgets/reschedule_sheet.dart';
import 'package:urban_eye/viewmodel/missed_pickup_view_model.dart';

/// Sprint 6 - US-29 (Waste Admin): missed pickup complaints, newest
/// first, with "Reschedule". Tabs: open / rescheduled.
class MissedPickupsAdminScreen extends StatefulWidget {
  const MissedPickupsAdminScreen({super.key});

  @override
  State<MissedPickupsAdminScreen> createState() => _MissedPickupsAdminScreenState();
}

class _MissedPickupsAdminScreenState extends State<MissedPickupsAdminScreen> {
  late final Stream<List<MissedPickupModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<MissedPickupViewModel>().watchAll();
  }

  Widget _list(List<MissedPickupModel> items, String emptyTitle) {
    if (items.isEmpty) {
      return EmptyState(icon: Icons.check_circle_outline, title: emptyTitle);
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final c in items)
          MissedPickupTile(
            complaint: c,
            onReschedule: () => showRescheduleSheet(context, c),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.waste,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const TText("Missed pickups"),
            bottom: TabBar(
              tabs: [
                Tab(text: tr("Open")),
                Tab(text: tr("Rescheduled")),
              ],
            ),
          ),
          body: StreamBuilder<List<MissedPickupModel>>(
            stream: _stream,
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const ListTileShimmer();
              final all = snapshot.data!;
              return TabBarView(
                children: [
                  _list(all.where((c) => c.isOpen).toList(), "No open complaints"),
                  _list(all.where((c) => !c.isOpen).toList(), "Nothing rescheduled yet"),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
