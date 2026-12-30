import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/truck/live_truck_map_screen.dart';

/// US-28 (citizen side): opens the live garbage truck map.
class LiveTrackingCard extends StatelessWidget {
  const LiveTrackingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.share_location, color: AppColors.success),
        title: const TText("Where is the garbage truck?"),
        subtitle: const TText(
          "Live location, route and arrival time",
          style: TextStyle(fontSize: 12.5),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LiveTruckMapScreen()),
        ),
      ),
    );
  }
}
