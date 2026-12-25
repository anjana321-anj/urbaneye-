import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_images.dart';

/// UrbanEye AI logo. [iconOnly] shows just the eye (no "UrbanEye AI" text).
class AppLogo extends StatelessWidget {
  final double height;
  final bool iconOnly;

  const AppLogo({super.key, this.height = 64, this.iconOnly = false});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      iconOnly ? appLogoIcon : appLogo,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
