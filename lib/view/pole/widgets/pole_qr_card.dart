import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:urban_eye/constants/app_colors.dart';
import 'package:urban_eye/model/pole_model.dart';
import 'package:urban_eye/view/common/widgets/t_text.dart';

/// US-32: the QR code to print and stick on the pole, with its ID below
/// (the ID can be typed when the QR code is damaged).
class PoleQrCard extends StatelessWidget {
  final PoleModel pole;

  const PoleQrCard({super.key, required this.pole});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            QrImageView(
              data: pole.qrData,
              version: QrVersions.auto,
              size: 200,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 8),
            Text(
              pole.poleId,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            const TText(
              "Take a screenshot and print it for the pole",
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}
