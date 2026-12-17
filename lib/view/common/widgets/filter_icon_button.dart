import 'package:flutter/material.dart';

/// Filter icon with a dot when any filter is active (feed + dashboards).
class FilterIconButton extends StatelessWidget {
  final bool active;
  final VoidCallback onPressed;

  const FilterIconButton({
    super.key,
    required this.active,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: "Filter",
      onPressed: onPressed,
      icon: Badge(
        isLabelVisible: active,
        smallSize: 8,
        child: const Icon(Icons.tune),
      ),
    );
  }
}
