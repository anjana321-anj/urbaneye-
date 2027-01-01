import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/parking_zone_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/parking_zone/parking_zone_editor_screen.dart';
import 'package:urban_eye/view/parking_zone/widgets/zone_tile.dart';
import 'package:urban_eye/viewmodel/parking_zone_view_model.dart';

/// Sprint 7 - US-20 (Parking Admin): add, edit and remove no-parking
/// zones. Citizens see them as red areas on the city map.
class ParkingZonesScreen extends StatefulWidget {
  const ParkingZonesScreen({super.key});

  @override
  State<ParkingZonesScreen> createState() => _ParkingZonesScreenState();
}

class _ParkingZonesScreenState extends State<ParkingZonesScreen> {
  late final Stream<List<ParkingZoneModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<ParkingZoneViewModel>().watchZones();
  }

  void _open(ParkingZoneModel? zone) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ParkingZoneEditorScreen(existing: zone)),
    );
  }

  Future<void> _delete(ParkingZoneViewModel vm, ParkingZoneModel zone) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("${tr("Remove")} ${zone.name}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const TText("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const TText("Remove")),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await vm.deleteZone(zone);
    Fluttertoast.showToast(msg: ok ? tr("Zone removed") : tr(vm.error ?? "Failed"));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ParkingZoneViewModel>();

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.parking,
      child: Scaffold(
        appBar: AppBar(title: const TText("No-parking zones")),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _open(null),
          icon: const Icon(Icons.add),
          label: const TText("Add zone"),
        ),
        body: StreamBuilder<List<ParkingZoneModel>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ListTileShimmer();
            final zones = snapshot.data!;
            if (zones.isEmpty) {
              return const EmptyState(
                icon: Icons.do_not_disturb_on_outlined,
                title: "No zones yet",
                message: "Add no-parking zones so citizens see them on the map.",
              );
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                for (final z in zones)
                  ZoneTile(zone: z, onTap: () => _open(z), onDelete: () => _delete(vm, z)),
              ],
            );
          },
        ),
      ),
    );
  }
}
