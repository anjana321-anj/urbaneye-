import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';

/// US-45.2: size of the flood-prone circle (50 m - 1 km).
class RadiusSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const RadiusSlider({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("${tr("Radius")}: ${value.round()} m"),
        Slider(
          value: value,
          min: 50,
          max: 1000,
          divisions: 19,
          label: "${value.round()} m",
          onChanged: onChanged,
        ),
      ],
    );
  }
}
