import 'package:flutter/material.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/view/streetlight_map/widgets/pole_status_style.dart';

/// US-33: coloured street light marker on the map.
class PoleStatusMarker extends StatelessWidget {
  final PoleModel pole;
  final VoidCallback onTap;

  const PoleStatusMarker({super.key, required this.pole, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: PoleStatusStyle.colorOf(pole.status),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: Icon(PoleStatusStyle.iconOf(pole.status), color: Colors.white, size: 16),
      ),
    );
  }
}
