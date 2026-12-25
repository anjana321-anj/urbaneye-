import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';

/// US-18: stamps date, time, GPS coordinates and tracking ID onto the photo.
/// The stamp is drawn into the pixels before upload, so the user cannot
/// remove or edit it inside the app.
class WatermarkService {
  static Future<Uint8List> stamp({
    required File photo,
    required DateTime capturedAt,
    required double latitude,
    required double longitude,
    required String trackingId,
  }) async {
    final bytes = await photo.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return bytes;

    // keep the upload small (US-05 "images are compressed before upload")
    final image = decoded.width > 1600
        ? img.copyResize(decoded, width: 1600)
        : decoded;

    final lines = [
      "Urban Eye  $trackingId",
      DateFormat('yyyy-MM-dd  HH:mm:ss').format(capturedAt),
      "GPS ${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}",
    ];

    const lineHeight = 30;
    final boxHeight = lines.length * lineHeight + 16;
    final top = image.height - boxHeight;

    img.fillRect(
      image,
      x1: 0,
      y1: top,
      x2: image.width,
      y2: image.height,
      color: img.ColorRgba8(0, 0, 0, 150),
    );

    for (int i = 0; i < lines.length; i++) {
      img.drawString(
        image,
        lines[i],
        font: img.arial24,
        x: 12,
        y: top + 8 + i * lineHeight,
        color: img.ColorRgb8(255, 255, 255),
      );
    }

    return Uint8List.fromList(img.encodeJpg(image, quality: 80));
  }
}
