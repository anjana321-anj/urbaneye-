import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/view/admin/offender_history_screen.dart';
import 'package:urban_eye/view/common/role_guard.dart';
import 'package:urban_eye/viewmodel/repeat_offender_view_model.dart';

/// Parking Admin: vehicles reported more than once.
class RepeatOffendersScreen extends StatefulWidget {
  const RepeatOffendersScreen({super.key});

  @override
  State<RepeatOffendersScreen> createState() => _RepeatOffendersScreenState();
}

class _RepeatOffendersScreenState extends State<RepeatOffendersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RepeatOffenderViewModel>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RepeatOffenderViewModel>();
    final offenders = vm.offenders;

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.parking,
      child: Scaffold(
        appBar: AppBar(title: const Text('Repeat offender vehicles')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: vm.search,
                decoration: const InputDecoration(
                  labelText: 'Search number plate',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Expanded(
              child: vm.loading
                  ? const Center(child: CircularProgressIndicator())
                  : vm.error != null
                      ? Center(child: Text(vm.error!))
                      : offenders.isEmpty
                          ? const Center(child: Text('No repeat offenders found'))
                          : RefreshIndicator(
                              onRefresh: vm.load,
                              child: ListView.builder(
                                itemCount: offenders.length,
                                itemBuilder: (context, i) {
                                  final o = offenders[i];
                                  final date = MaterialLocalizations.of(context)
                                      .formatMediumDate(o.lastSeen);
                                  return ListTile(
                                    leading: CircleAvatar(
                                      child: Text('${o.violationCount}'),
                                    ),
                                    title: Text(o.plateNumber),
                                    subtitle: Text('Last reported: $date'),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            OffenderHistoryScreen(offender: o),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
