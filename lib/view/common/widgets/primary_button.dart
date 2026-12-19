import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_language.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

/// Full-width button used on every form. Shows a spinner while loading.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final Color? color;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      width: double.infinity,
      child: ElevatedButton(
        style: color == null
            ? null
            : ElevatedButton.styleFrom(backgroundColor: color),
        onPressed: loading ? null : onPressed,
        child: loading
            ? SpinKitThreeBounce(color: Colors.white, size: 20)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(tr(label), overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
      ),
    );
  }
}
