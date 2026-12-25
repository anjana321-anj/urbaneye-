import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/truck/truck_form_screen.dart';
import 'package:urban_eye/view/truck/widgets/truck_tile.dart';
import 'package:urban_eye/viewmodel/truck_view_model.dart';

/// Sprint 5 - US-27: Waste Admin adds garbage trucks and the wards on
/// their route. Citizens of those wards get the arrival notification.
class ManageTrucksScreen extends StatefulWidget {
  const ManageTrucksScreen({super.key});

  @override
  State<ManageTrucksScreen> createState() => _ManageTrucksScreenState();
}

class _ManageTrucksScreenState extends State<ManageTrucksScreen> {
  late final Stream<List<TruckModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<TruckViewModel>().watchTrucks();
  }

  void _openForm([TruckModel? truck]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TruckFormScreen(existing: truck)),
    );
  }

  Future<void> _delete(TruckModel truck) async {
    final vm = context.read<TruckViewModel>();
    final ok = await vm.deleteTruck(truck);
    Fluttertoast.showToast(msg: tr(ok ? "Truck removed" : (vm.error ?? "Failed")));
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.waste,
      child: Scaffold(
        appBar: AppBar(title: const TText("Garbage trucks")),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openForm(),
          icon: const Icon(Icons.add),
          label: const TText("Add truck"),
        ),
        body: StreamBuilder<List<TruckModel>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ListTileShimmer(count: 4);
            final trucks = snapshot.data!;
            if (trucks.isEmpty) {
              return const EmptyState(
                icon: Icons.local_shipping_outlined,
                title: "No trucks yet",
                message: "Add a truck and the wards on its route.",
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: trucks.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) => TruckTile(
                truck: trucks[index],
                onEdit: () => _openForm(trucks[index]),
                onDelete: () => _delete(trucks[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}
