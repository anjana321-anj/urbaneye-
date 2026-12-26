import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/view/permit/widgets/permit_status_pill.dart';

/// One permit in the Construction Admin list (US-51).
class PermitTile extends StatelessWidget {
  final BuildingPermitModel permit;
  final VoidCallback onTap;

  const PermitTile({super.key, required this.permit, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.apartment_outlined),
        title: Text(permit.permitNumber, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(
          "${tr("House")} ${permit.houseNumber} · ${tr("Ward")} ${permit.ward} · "
          "${permit.approvedFloors} ${tr("floor(s)")} · ${DateFormat('d MMM yyyy').format(permit.validUntil)}",
        ),
        trailing: PermitStatusPill(status: permit.currentStatus),
      ),
    );
  }
}
