import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/truck_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/truck/widgets/duty_status_card.dart';
import 'package:urban_eye/view/truck/widgets/truck_tile.dart';
import 'package:urban_eye/viewmodel/truck_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 5 - US-27: the truck driver (a Waste field worker) starts duty;
/// while this screen is open the phone shares the truck position at least
/// every 30 seconds, so citizens on the route get the arrival alert.
/// Sprint 6 - US-28: sharing works only in the truck's working hours and
/// stops by itself when they end; citizens see the truck live.
class DriverDutyScreen extends StatefulWidget {
  const DriverDutyScreen({super.key});

  @override
  State<DriverDutyScreen> createState() => _DriverDutyScreenState();
}

class _DriverDutyScreenState extends State<DriverDutyScreen> {
  late final Stream<List<TruckModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = context.read<TruckViewModel>().watchTrucks();
  }

  TruckModel? _activeTruck(List<TruckModel> trucks, String? id) {
    for (final t in trucks) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> _start(TruckViewModel vm, TruckModel truck) async {
    final driver = context.read<UserViewModel>().currentUser!;
    final ok = await vm.startDuty(truck, driver);
    Fluttertoast.showToast(
      msg: tr(ok ? "Duty started - sharing truck location" : (vm.error ?? "Failed")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TruckViewModel>();

    return RoleGuard(
      allowed: const [Roles.fieldWorker],
      child: Scaffold(
        appBar: AppBar(title: const TText("Truck duty")),
        body: StreamBuilder<List<TruckModel>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ListTileShimmer(count: 3);
            final trucks = snapshot.data!;
            if (trucks.isEmpty) {
              return const EmptyState(
                icon: Icons.local_shipping_outlined,
                title: "No trucks added yet",
                message: "Ask the Waste Admin to add your truck.",
              );
            }
            final active = _activeTruck(trucks, vm.dutyTruckId);

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (active != null)
                  DutyStatusCard(
                    truck: active,
                    lastSent: vm.lastSent,
                    onStop: () => vm.endDuty(active),
                  )
                else ...[
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: TText("Choose your truck and start duty:"),
                  ),
                  for (final truck in trucks)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TruckTile(
                        truck: truck,
                        onStartDuty: truck.onDuty ? null : () => _start(vm, truck),
                      ),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
