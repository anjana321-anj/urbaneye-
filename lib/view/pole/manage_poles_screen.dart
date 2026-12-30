import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/pole/pole_form_screen.dart';
import 'package:urban_eye/view/pole/widgets/pole_tile.dart';
import 'package:urban_eye/viewmodel/pole_view_model.dart';

/// Sprint 6 - US-32 (Streetlight Admin): poles with their IDs and QR codes.
/// Citizens scan these codes when reporting a faulty light.
class ManagePolesScreen extends StatefulWidget {
  const ManagePolesScreen({super.key});

  @override
  State<ManagePolesScreen> createState() => _ManagePolesScreenState();
}

class _ManagePolesScreenState extends State<ManagePolesScreen> {
  late final Stream<List<PoleModel>> _stream;
  String query = "";

  @override
  void initState() {
    super.initState();
    _stream = context.read<PoleViewModel>().watchPoles();
  }

  void _open(PoleModel? pole) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PoleFormScreen(existing: pole)),
    );
  }

  Future<void> _delete(PoleViewModel vm, PoleModel pole) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("${tr("Remove pole")} ${pole.poleId}?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const TText("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const TText("Remove")),
        ],
      ),
    );
    if (yes != true) return;
    final ok = await vm.deletePole(pole);
    Fluttertoast.showToast(msg: ok ? tr("Pole removed") : tr(vm.error ?? "Failed"));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<PoleViewModel>();

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.streetLight,
      child: Scaffold(
        appBar: AppBar(title: const TText("Street light poles")),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _open(null),
          icon: const Icon(Icons.add),
          label: const TText("Add pole"),
        ),
        body: StreamBuilder<List<PoleModel>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ListTileShimmer();
            final poles = snapshot.data!
                .where((p) => p.poleId.contains(query.toUpperCase()))
                .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: tr("Search pole ID"),
                  ),
                  onChanged: (value) => setState(() => query = value.trim()),
                ),
                const SizedBox(height: 12),
                if (poles.isEmpty)
                  const EmptyState(
                    icon: Icons.qr_code_2,
                    title: "No poles yet",
                    message: "Add poles so citizens can scan their QR codes.",
                  )
                else
                  for (final pole in poles)
                    PoleTile(
                      pole: pole,
                      onTap: () => _open(pole),
                      onDelete: () => _delete(vm, pole),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
