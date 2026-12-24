import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/view/offender/plate_history_screen.dart';

/// US-19.3 on a parking report: opens the full history of the plate.
class PlateHistoryTile extends StatelessWidget {
  final String plateNumber;

  const PlateHistoryTile({super.key, required this.plateNumber});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: ListTile(
        leading: const Icon(Icons.history, color: AppColors.primary),
        title: Text("${tr("Violation history of")} $plateNumber"),
        subtitle: Text(tr("See how many times this vehicle was reported")),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PlateHistoryScreen(plateNumber: plateNumber),
          ),
        ),
      ),
    );
  }
}
