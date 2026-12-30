import 'package:flutter/material.dart';
import 'package:urban_eye/model/flood_area_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/flood_area/widgets/flood_area_tile.dart';

/// US-45: details of a flood-prone area tapped on the city map.
Future<void> showFloodAreaSheet(BuildContext context, FloodAreaModel area) {
  return showModalBottomSheet(
    context: context,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloodAreaTile(area: area),
          const TText("Avoid this area during heavy rain."),
        ],
      ),
    ),
  );
}
