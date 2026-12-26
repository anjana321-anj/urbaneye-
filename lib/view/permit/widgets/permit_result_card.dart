import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/model/building_permit_model.dart';
import 'package:urban_eye/view/permit/widgets/permit_status_pill.dart';

/// US-51.2: permit status, approved floors and validity date.
class PermitResultCard extends StatelessWidget {
  final BuildingPermitModel permit;
  final VoidCallback? onReport; // shown when the permit is not valid

  const PermitResultCard({super.key, required this.permit, this.onReport});

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(tr(label), style: const TextStyle(color: AppColors.textGrey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('d MMM yyyy');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "${tr("Permit")} ${permit.permitNumber}",
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
                PermitStatusPill(status: permit.currentStatus),
              ],
            ),
            _row("House number", permit.houseNumber),
            _row("Ward", "${permit.ward}"),
            if (permit.address.isNotEmpty) _row("Address", permit.address),
            _row("Approved floors", "${permit.approvedFloors}"),
            _row("Issued on", format.format(permit.issuedOn)),
            _row("Valid until", format.format(permit.validUntil)),
            if (!permit.isValid && onReport != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onReport,
                  icon: const Icon(Icons.report_outlined, color: AppColors.danger),
                  label: Text(
                    tr("Report this building"),
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
