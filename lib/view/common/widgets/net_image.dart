import 'package:flutter/material.dart';
import 'package:urban_eye/view/common/widgets/shimmer_box.dart';

/// Network image that shows a shimmer while loading and an icon on error.
class NetImage extends StatelessWidget {
  final String? url;
  final double? height;
  final double? width;
  final BorderRadius? radius;
  final IconData fallbackIcon;

  const NetImage(
    this.url, {
    super.key,
    this.height,
    this.width,
    this.radius,
    this.fallbackIcon = Icons.image_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = radius ?? BorderRadius.zero;
    final fallback = Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: borderRadius,
      ),
      child: Icon(fallbackIcon, color: const Color(0xFF6B7280)),
    );

    if (url == null) return fallback;

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        url!,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => fallback,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : ShimmerBox(height: height ?? 100, width: width, radius: 0),
      ),
    );
  }
}
