import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';
import 'package:urban_eye/view/pole/widgets/scan_frame_overlay.dart';

/// Sprint 6 - US-32: scans the QR code on a street light pole and returns
/// its text (e.g. "UE-POLE:KMC-10-0231") to the report form.
class PoleScannerScreen extends StatefulWidget {
  const PoleScannerScreen({super.key});

  @override
  State<PoleScannerScreen> createState() => _PoleScannerScreenState();
}

class _PoleScannerScreenState extends State<PoleScannerScreen> {
  final MobileScannerController controller = MobileScannerController();
  bool done = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (done) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().isNotEmpty) {
        done = true;
        Navigator.pop(context, value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TText("Scan pole QR code"),
        actions: [
          IconButton(
            onPressed: () => controller.toggleTorch(),
            icon: const Icon(Icons.flashlight_on_outlined),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(controller: controller, onDetect: _onDetect),
          const ScanFrameOverlay(),
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
              ),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.keyboard_outlined),
              label: const TText("QR damaged? Type the pole ID instead"),
            ),
          ),
        ],
      ),
    );
  }
}
