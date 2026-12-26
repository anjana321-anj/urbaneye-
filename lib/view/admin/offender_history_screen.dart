import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_constants.dart';
import 'package:urban_eye/constants/report_categories.dart';
import 'package:urban_eye/model/repeat_offender.dart';
import 'package:urban_eye/view/common/role_guard.dart';

/// All verified violations of one vehicle.
class OffenderHistoryScreen extends StatelessWidget {
  final RepeatOffender offender;

  const OffenderHistoryScreen({super.key, required this.offender});

  @override
  Widget build(BuildContext context) {
    final format = MaterialLocalizations.of(context);

    return RoleGuard(
      allowed: const [Roles.deptAdmin, Roles.superAdmin],
      department: Categories.parking,
      child: Scaffold(
        appBar: AppBar(title: Text(offender.plateNumber)),
        body: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: offender.reports.length,
          itemBuilder: (context, i) {
            final r = offender.reports[i];
            return Card(
              child: ListTile(
                leading: r.coverImage == null
                    ? const Icon(Icons.local_parking)
                    : Image.network(
                        r.coverImage!,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image),
                      ),
                title: Text(r.violationType ?? r.subCategory),
                subtitle: Text(
                  '${r.trackingId}\n${r.address}\n'
                  '${format.formatMediumDate(r.capturedAt)} - ${r.status}',
                ),
                isThreeLine: true,
              ),
            );
          },
        ),
      ),
    );
  }
}
