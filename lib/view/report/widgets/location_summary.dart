import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';

/// Shows the detected address and coordinates, a shimmer while
/// locating, or the error (e.g. GPS turned off).
class LocationSummary extends StatelessWidget {
  final bool loading;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? error;

  const LocationSummary({
    super.key,
    required this.loading,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ShimmerBox(height: 16, width: 220),
          SizedBox(height: 8),
          ShimmerBox(height: 12, width: 140),
        ],
      );
    }
    if (address == null) {
      return Text(
        tr(error ?? "Location not added yet"),
        style: TextStyle(
          color: error != null ? AppColors.danger : AppColors.textGrey,
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.place, color: AppColors.danger),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(address!, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(
                "${latitude?.toStringAsFixed(5)}, ${longitude?.toStringAsFixed(5)}",
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
