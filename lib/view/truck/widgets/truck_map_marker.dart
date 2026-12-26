import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// US-28: green truck icon on the live map.
class TruckMapMarker extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;

  const TruckMapMarker({super.key, this.selected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDark : AppColors.success,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
        ),
        child: const Icon(Icons.local_shipping, color: Colors.white, size: 20),
      ),
    );
  }
}
