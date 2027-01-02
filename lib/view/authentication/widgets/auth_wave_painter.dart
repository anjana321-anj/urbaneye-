import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:urban_eye/constants/app_colors.dart';

/// Waves behind the login / sign up screen, in the colours of the logo.
///
/// Every band is the area below one curve, painted one over the other.
/// A curve is five heights (at 0, 25, 50, 75 and 100% of the width) that move
/// from below the screen to their final place; the left side moves first,
/// which makes the bands sweep up diagonally.
class AuthWavePainter extends CustomPainter {
  /// 0 = plain splash colour, 1 = login waves in place.
  final double intro;

  /// 0 = log in, 1 = sign up.
  final double mode;

  /// Height of the coloured header above the white form.
  final double headerHeight;
  final double screenHeight;

  /// How far the white form is still below its final place.
  final double sheetOffset;

  const AuthWavePainter({
    required this.intro,
    required this.mode,
    required this.headerHeight,
    required this.screenHeight,
    required this.sheetOffset,
  });

  static const _login = <_Band>[
    _Band([AppColors.waveDeep, AppColors.waveDeep], [-.9, -.8, -.7, -.6, -.5]),
    _Band([AppColors.primaryDark, Color(0xFF154C86)], [.34, .36, .16, -.08, -.14]),
    _Band([AppColors.primary, Color(0xFF2673BC)], [.40, .45, .30, .08, .04]),
    _Band([Color(0xFF2B7FC9), AppColors.waveSky], [.45, .53, .44, .24, .22]),
    _Band([AppColors.waveSky, AppColors.waveIce], [.50, .61, .58, .42, .36]),
    _Band([AppColors.waveDeep, AppColors.primaryDark], [.54, .67, .69, .58, .53]),
  ];

  static const _signUp = <_Band>[
    _Band([AppColors.accent, AppColors.waveSky], [-1.5, -1.0, -.70, -.40, -.06]),
    _Band([AppColors.waveIce, AppColors.waveSky], [-1.4, -.85, -.42, .02, .58]),
    _Band([AppColors.accent, Color(0xFF2B7FC9)], [-1.3, -.7, -.24, .24, .82]),
    _Band([AppColors.primary, AppColors.primary], [-1.2, -.55, -.08, .44, 1.06]),
  ];

  static const _sheetIntro = [.10, -.03, -.09, -.03, .07];
  static const _sheetLogin = [.03, .035, 0.0, -.035, -.045];
  static const _sheetSignUp = [.02, .0, -.02, -.035, -.02];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.primary);

    _paintBands(canvas, size, _login, intro, screenHeight);
    _paintBands(canvas, size, _signUp, mode, headerHeight);

    // white form with two thin ribbons on its edge while it moves
    final heights = [
      for (int i = 0; i < 5; i++)
        headerHeight +
            sheetOffset +
            headerHeight *
                _lerp(_lerp(_sheetIntro[i], _sheetLogin[i], intro),
                    _sheetSignUp[i], mode),
    ];
    final ribbon =
        26 * math.sin(math.pi * intro.clamp(0.0, 1.0)) + 7 * math.sin(math.pi * mode);
    if (ribbon > 0.3) {
      _fillBelow(canvas, size, [for (final y in heights) y - ribbon * 2],
          const [Color(0xFF2B7FC9), AppColors.waveSky]);
      _fillBelow(canvas, size, [for (final y in heights) y - ribbon],
          const [AppColors.waveSky, AppColors.waveIce]);
    }
    _fillBelow(canvas, size, heights, const [Colors.white, Colors.white]);
  }

  void _paintBands(
      Canvas canvas, Size size, List<_Band> bands, double t, double travel) {
    if (t <= 0) return;
    for (int b = 0; b < bands.length; b++) {
      final heights = <double>[
        for (int i = 0; i < 5; i++)
          () {
            final delay = 0.30 * b / (bands.length - 1) + 0.045 * i;
            final p = Curves.easeInOutCubic
                .transform(((t - delay) / 0.52).clamp(0.0, 1.0));
            final start = travel + headerHeight * 0.15;
            return _lerp(start, bands[b].end[i] * headerHeight, p);
          }(),
      ];
      _fillBelow(canvas, size, heights, bands[b].colors);
    }
  }

  void _fillBelow(
      Canvas canvas, Size size, List<double> y, List<Color> colors) {
    final dx = size.width / 4;
    final path = Path()..moveTo(0, y[0]);
    for (int i = 0; i < 4; i++) {
      // Catmull-Rom spline as a cubic Bezier
      final before = y[math.max(0, i - 1)];
      final after = y[math.min(4, i + 2)];
      path.cubicTo(
        dx * (i + 1 / 3), y[i] + (y[i + 1] - before) / 6,
        dx * (i + 2 / 3), y[i + 1] - (after - y[i]) / 6,
        dx * (i + 1), y[i + 1],
      );
    }
    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..isAntiAlias = true
        ..shader = LinearGradient(colors: colors)
            .createShader(Rect.fromLTWH(0, 0, size.width, headerHeight)),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  bool shouldRepaint(AuthWavePainter old) =>
      old.intro != intro ||
      old.mode != mode ||
      old.headerHeight != headerHeight ||
      old.screenHeight != screenHeight ||
      old.sheetOffset != sheetOffset;
}

class _Band {
  final List<Color> colors;

  /// Final heights, as a part of the header height.
  final List<double> end;

  const _Band(this.colors, this.end);
}
