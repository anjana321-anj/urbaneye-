import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/section_title.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/road_closure/road_closure_form_screen.dart';
import 'package:urban_eye/view/road_closure/widgets/road_closure_tile.dart';
import 'package:urban_eye/viewmodel/road_closure_view_model.dart';

/// Sprint 6 - US-39 (Road Admin): current, upcoming and past road
/// closures. "Post closure" alerts citizens of the nearby wards.
class RoadClosuresScreen extends StatefulWidget {
  const RoadClosuresScreen({super.key});

  @override
  State<RoadClosuresScreen> createState() => _RoadClosuresScreenState();
}

class _RoadClosuresScreenState extends State<RoadClosuresScreen> {
  late final Stream<List<RoadClosureModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<RoadClosureViewModel>().watchClosures();
  }

  Future<void> _delete(RoadClosureViewModel vm, RoadClosureModel closure) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("${tr("Remove")} ${closure.roadName}?"),
        content: const TText("It will disappear from the city map."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const TText("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const TText("Remove")),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await vm.deleteClosure(closure);
    Fluttertoast.showToast(msg: ok ? tr("Closure removed") : tr(vm.error ?? "Failed"));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<RoadClosureViewModel>();

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.road,
      child: Scaffold(
        appBar: AppBar(title: const TText("Road closures")),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RoadClosureFormScreen()),
          ),
          icon: const Icon(Icons.add),
          label: const TText("Post closure"),
        ),
        body: StreamBuilder<List<RoadClosureModel>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ListTileShimmer();
            final all = snapshot.data!;
            final active = all.where((c) => c.isActive).toList();
            final past = all.where((c) => !c.isActive).toList().reversed.toList();
            if (all.isEmpty) {
              return const EmptyState(
                icon: Icons.add_road,
                title: "No road closures",
                message: "Post a closure to alert citizens and show it on the map.",
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
              children: [
                const SectionTitle("Current and upcoming"),
                if (active.isEmpty) const TText("None"),
                for (final c in active)
                  RoadClosureTile(closure: c, onDelete: () => _delete(vm, c)),
                if (past.isNotEmpty) ...[
                  const SectionTitle("Ended"),
                  for (final c in past.take(20)) RoadClosureTile(closure: c),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
