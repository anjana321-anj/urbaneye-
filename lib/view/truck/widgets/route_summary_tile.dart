import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/constants/app_language.dart';

/// US-28.3: "Route on map: 6 stops" - opens the route editor.
class RouteSummaryTile extends StatelessWidget {
  final int stopCount;
  final VoidCallback onTap;

  const RouteSummaryTile({super.key, required this.stopCount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: ListTile(
        leading: const Icon(Icons.route, color: AppColors.primary),
        title: Text(tr("Route on the map")),
        subtitle: Text(
          stopCount == 0
              ? tr("Not drawn yet - tap to draw the route")
              : "$stopCount ${tr("stop(s) - tap to change")}",
        ),
        trailing: const Icon(Icons.edit_location_alt_outlined),
        onTap: onTap,
      ),
    );
  }
}
