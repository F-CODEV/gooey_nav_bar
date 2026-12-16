import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../gooey_nav_style.dart';

/// Outline of the bar: a rounded rectangle with a smooth notch at the center.
Path barPath(Size size, GooeyNavStyle style) {
  final double w = size.width;
  final double h = size.height;
  final double cx = w / 2;
  final double notch = style.fabSize / 2 + style.notchMargin;
  final double cy = style.notchDepthOffset;
  final double curve = style.barCurvature;
  final double shoulder = style.notchSmoothness;
  final double r = math.min(style.barRadius, (h - 2 * curve) / 2);
  final double left = cx - notch;
  final double right = cx + notch;

  return Path()
    ..moveTo(0, curve + r)
    ..quadraticBezierTo(0, curve, r, curve)
    ..quadraticBezierTo(
        (r + left - shoulder) / 2, curve * 0.5, left - shoulder, 0)
    ..cubicTo(left - shoulder * 0.25, 0, left, cy * 0.25, left, cy)
    ..arcToPoint(
      Offset(right, cy),
      radius: Radius.circular(notch),
      clockwise: false,
    )
    ..cubicTo(right, cy * 0.25, right + shoulder * 0.25, 0, right + shoulder, 0)
    ..quadraticBezierTo(
      (w - r + right + shoulder) / 2,
      curve * 0.5,
      w - r,
      curve,
    )
    ..quadraticBezierTo(w, curve, w, curve + r)
    ..lineTo(w, h - curve - r)
    ..quadraticBezierTo(w, h - curve, w - r, h - curve)
    ..quadraticBezierTo(cx, h + curve, r, h - curve)
    ..quadraticBezierTo(0, h - curve, 0, h - curve - r)
    ..close();
}

/// Paints the bar.
class BarPainter extends CustomPainter {
  /// Creates the painter.
  BarPainter(this.style);

  /// Shape and colors.
  final GooeyNavStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = _path = barPath(size, style);
    for (final BoxShadow shadow in style.barShadows) {
      canvas.drawPath(path.shift(shadow.offset), shadow.toPaint());
    }
    final Gradient? gradient = style.barGradient;
    final paint = Paint()..color = style.barColor;
    if (gradient != null) {
      paint
        ..color = const Color(0xFF000000)
        ..shader = gradient.createShader(Offset.zero & size);
    }
    canvas.drawPath(path, paint);
  }

  Path? _path;

  // Only the bar itself blocks taps; the notch and margins let them through.
  @override
  bool hitTest(Offset position) => _path?.contains(position) ?? false;

  @override
  bool shouldRepaint(BarPainter oldDelegate) => style != oldDelegate.style;
}
