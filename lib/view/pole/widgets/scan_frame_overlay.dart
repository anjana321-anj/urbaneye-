import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// White square that shows where to hold the QR code (US-32).
class ScanFrameOverlay extends StatelessWidget {
  const ScanFrameOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 240,
            width: 240,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 4),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const TText(
              "Point the camera at the QR code on the pole",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
