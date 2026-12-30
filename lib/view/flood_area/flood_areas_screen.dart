import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/flood_area/flood_area_form_screen.dart';
import 'package:urban_eye/view/flood_area/widgets/flood_area_tile.dart';
import 'package:urban_eye/viewmodel/flood_area_view_model.dart';
import 'package:urban_eye/viewmodel/user_view_model.dart';

/// Sprint 6 - US-45 Flood-prone area map (Water & Drainage Admin)
///  1. areas with 3+ waterlogging reports within 300 m appear automatically
///  2. the admin adds or removes areas
///  3. citizens turn the layer on or off on the city map
class FloodAreasScreen extends StatefulWidget {
  const FloodAreasScreen({super.key});

  @override
  State<FloodAreasScreen> createState() => _FloodAreasScreenState();
}

class _FloodAreasScreenState extends State<FloodAreasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<FloodAreaViewModel>().loadAreas(),
    );
  }

  Future<void> _remove(FloodAreaViewModel vm, FloodAreaModel area) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("${tr("Remove")} ${area.name}?"),
        content: TText(
          area.isAuto
              ? "This area was found from reports. It will be hidden from the map."
              : "The area will be deleted from the map.",
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const TText("Cancel")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const TText("Remove")),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final admin = context.read<UserViewModel>().currentUser!;
    final ok = await vm.removeArea(area, admin);
    Fluttertoast.showToast(msg: ok ? tr("Area removed") : tr(vm.error ?? "Failed"));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FloodAreaViewModel>();

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.water,
      child: Scaffold(
        appBar: AppBar(title: const TText("Flood-prone areas")),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const FloodAreaFormScreen()),
          ),
          icon: const Icon(Icons.add_location_alt_outlined),
          label: const TText("Add area"),
        ),
        body: RefreshIndicator(
          onRefresh: vm.loadAreas,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            children: [
              const TText(
                "Areas with 3 or more waterlogging reports within 300 m are marked automatically.",
                style: TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: 12),
              if (vm.loading && vm.areas.isEmpty)
                const ListTileShimmer(count: 4, scrollable: false)
              else if (vm.areas.isEmpty)
                const EmptyState(icon: Icons.flood_outlined, title: "No flood-prone areas yet")
              else
                for (final area in vm.areas)
                  FloodAreaTile(area: area, onRemove: () => _remove(vm, area)),
            ],
          ),
        ),
      ),
    );
  }
}
