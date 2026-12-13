import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_images.dart';

/// Urban Eye logo from assets/images/logo.png.
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.27),
      child: Image.asset(appLogo, height: size, width: size),
    );
  }
}
