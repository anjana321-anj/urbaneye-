import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_images.dart';

/// Logo + name used on the blue splash and login header.
/// [progress] 0 -> 1: the two halves of the eye slide together like
/// eyelids, then the name is written from left to right.
class BrandLockup extends StatelessWidget {
  static const double eyeHeight = 60;
  static const double eyeWidth = eyeHeight * 824 / 514;

  final double progress;

  const BrandLockup({super.key, this.progress = 1});

  @override
  Widget build(BuildContext context) {
    final join =
        const Interval(0, 0.55, curve: Curves.easeOutCubic).transform(progress);
    final name =
        const Interval(0.5, 1, curve: Curves.easeOut).transform(progress);

    return MediaQuery.withNoTextScaling(
      child: Semantics(
        label: "UrbanEye AI",
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown, // narrow screens
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: eyeWidth,
                height: eyeHeight,
                child: join == 1
                    ? _eye()
                    : Stack(
                        clipBehavior: Clip.none,
                        children: [
                          _half(top: true, join: join),
                          _half(top: false, join: join),
                        ],
                      ),
              ),
              const SizedBox(width: 12),
              WipeReveal(
                progress: name,
                child: const Text(
                  "UrbanEye AI",
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eye() => Image.asset(
        appLogoEye,
        width: eyeWidth,
        height: eyeHeight,
        filterQuality: FilterQuality.medium,
      );

  Widget _half({required bool top, required double join}) {
    final side = top ? 1.0 : -1.0;
    return Transform.translate(
      offset: Offset(44 * side, -26 * side) * (1 - join),
      child: Opacity(
        opacity: join,
        child: ClipRect(clipper: _HalfClipper(top), child: _eye()),
      ),
    );
  }
}

class _HalfClipper extends CustomClipper<Rect> {
  final bool top;

  const _HalfClipper(this.top);

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, top ? 0 : size.height / 2, size.width, size.height / 2);

  @override
  bool shouldReclip(_HalfClipper oldClipper) => oldClipper.top != top;
}

/// Shows [child] from left to right with a soft edge.
class WipeReveal extends StatelessWidget {
  final double progress;
  final Widget child;

  const WipeReveal({super.key, required this.progress, required this.child});

  @override
  Widget build(BuildContext context) {
    if (progress >= 1) return child;
    const edge = 0.3;
    final start = progress * (1 + edge) - edge;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        colors: const [Colors.white, Color(0x00FFFFFF)],
        stops: [start.clamp(0.0, 1.0), (start + edge).clamp(0.0, 1.0)],
      ).createShader(rect),
      // the gradient clamps to white at 0, so hide the child completely there
      child: Opacity(opacity: progress <= 0 ? 0 : 1, child: child),
    );
  }
}
