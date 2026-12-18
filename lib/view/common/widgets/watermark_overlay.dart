import 'package:flutter/material.dart';
import 'package:urban_eye/services/watermark_service.dart';

/// US-07: Overlay badge showing timestamp and GPS coordinates on top of photos/videos.
class WatermarkOverlay extends StatelessWidget {
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final int? ward;

  const WatermarkOverlay({
    super.key,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.ward,
  });

  @override
  Widget build(BuildContext context) {
    final text = WatermarkService.generateWatermarkText(
      dateTime: timestamp,
      latitude: latitude,
      longitude: longitude,
      ward: ward,
    );

    return Positioned(
      bottom: 12,
      left: 12,
      right: 12,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(180),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            const Icon(Icons.verified_outlined, color: Colors.amber, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
