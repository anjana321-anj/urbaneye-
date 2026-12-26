import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/view/common/widgets/empty_state.dart';
import 'package:urban_eye/view/common/widgets/list_tile_shimmer.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/permit/permit_form_screen.dart';
import 'package:urban_eye/view/permit/widgets/permit_tile.dart';
import 'package:urban_eye/viewmodel/permit_view_model.dart';

/// Sprint 6 - US-51 (Construction Admin): building permits that citizens
/// can look up.
class ManagePermitsScreen extends StatefulWidget {
  const ManagePermitsScreen({super.key});

  @override
  State<ManagePermitsScreen> createState() => _ManagePermitsScreenState();
}

class _ManagePermitsScreenState extends State<ManagePermitsScreen> {
  late final Stream<List<BuildingPermitModel>> _stream;
  String query = "";

  @override
  void initState() {
    super.initState();
    _stream = context.read<PermitViewModel>().watchAll();
  }

  void _open(BuildingPermitModel? permit) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PermitFormScreen(existing: permit)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.construction,
      child: Scaffold(
        appBar: AppBar(title: const TText("Building permits")),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _open(null),
          icon: const Icon(Icons.add),
          label: const TText("Add permit"),
        ),
        body: StreamBuilder<List<BuildingPermitModel>>(
          stream: _stream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const ListTileShimmer();
            final q = query.toUpperCase();
            final permits = snapshot.data!
                .where((p) =>
                    p.permitNumber.contains(q) || p.houseNumber.toUpperCase().contains(q))
                .toList();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: tr("Search permit or house number"),
                  ),
                  onChanged: (value) => setState(() => query = value.trim()),
                ),
                const SizedBox(height: 12),
                if (permits.isEmpty)
                  const EmptyState(icon: Icons.apartment_outlined, title: "No permits found")
                else
                  for (final p in permits) PermitTile(permit: p, onTap: () => _open(p)),
              ],
            );
          },
        ),
      ),
    );
  }
}
