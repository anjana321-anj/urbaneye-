import 'package:flutter/material.dart';
import 'package:urban_eye/model/road_closure_model.dart';
import 'package:urban_eye/view/road_closure/widgets/road_closure_tile.dart';

/// US-39.3: details of a closed road tapped on the city map.
Future<void> showClosureMapSheet(BuildContext context, RoadClosureModel closure) {
  return showModalBottomSheet(
    context: context,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [RoadClosureTile(closure: closure)],
      ),
    ),
  );
}
