import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/primary_button.dart';

/// Bottom card on the map: coordinates, boundary warning, confirm button.
class MapPinCard extends StatelessWidget {
  final double latitude;
  final double longitude;
  final bool inside;
  final bool loading;
  final VoidCallback onConfirm;

  const MapPinCard({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.inside,
    required this.loading,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (!inside)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: TText(
                  "Outside Kathmandu Metropolitan City boundary",
                  style: TextStyle(color: AppColors.warning),
                ),
              ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: "Use this location",
              loading: loading,
              onPressed: onConfirm,
            ),
          ],
        ),
      ),
    );
  }
}
