import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-39.3: red "no entry" marker for a closed road.
class ClosureMapMarker extends StatelessWidget {
  final VoidCallback onTap;

  const ClosureMapMarker({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: const Icon(Icons.block, color: Colors.white, size: 18),
      ),
    );
  }
}
