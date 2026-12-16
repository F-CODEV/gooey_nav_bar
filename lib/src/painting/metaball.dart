import 'dart:math' as math;
import 'dart:ui';

/// Returns the liquid "neck" joining two circles, or `null` when they should
/// not be joined (too far apart, empty, or one inside the other).
///
/// The path only covers the neck; draw it together with both circles.
Path? metaballBridge(
  Offset center1,
  double radius1,
  Offset center2,
  double radius2, {
  required double maxDistance,
  double spread = 0.5,
  double handleSize = 2.4,
}) {
  if (radius1 <= 0.5 || radius2 <= 0.5) return null;
  final Offset delta = center2 - center1;
  final double d = delta.distance;
  if (d > maxDistance || d <= (radius1 - radius2).abs()) return null;

  double safeAcos(double x) => math.acos(x.clamp(-1.0, 1.0));

  // Half-angles of the overlap, zero when the circles do not touch.
  var u1 = 0.0;
  var u2 = 0.0;
  if (d < radius1 + radius2) {
    u1 = safeAcos(
      (radius1 * radius1 + d * d - radius2 * radius2) / (2 * radius1 * d),
    );
    u2 = safeAcos(
      (radius2 * radius2 + d * d - radius1 * radius1) / (2 * radius2 * d),
    );
  }

  final double angle = delta.direction;
  final double tangent = safeAcos((radius1 - radius2) / d);
  final double a1 = angle + u1 + (tangent - u1) * spread;
  final double a2 = angle - u1 - (tangent - u1) * spread;
  final double a3 = angle + math.pi - u2 - (math.pi - u2 - tangent) * spread;
  final double a4 = angle - math.pi + u2 + (math.pi - u2 - tangent) * spread;

  final Offset p1 = center1 + Offset.fromDirection(a1, radius1);
  final Offset p2 = center1 + Offset.fromDirection(a2, radius1);
  final Offset p3 = center2 + Offset.fromDirection(a3, radius2);
  final Offset p4 = center2 + Offset.fromDirection(a4, radius2);

  final double total = radius1 + radius2;
  final double handle =
      math.min(spread * handleSize, (p1 - p3).distance / total) *
          math.min(1.0, d * 2 / total);
  // A handle longer than half the neck makes its two sides cross, which
  // happens to the bigger circle when the radii are very different.
  final double limit = (p1 - p3).distance / 2;
  final double length1 = math.min(radius1 * handle, limit);
  final double length2 = math.min(radius2 * handle, limit);
  const double quarter = math.pi / 2;

  final Offset h1 = p1 + Offset.fromDirection(a1 - quarter, length1);
  final Offset h2 = p2 + Offset.fromDirection(a2 + quarter, length1);
  final Offset h3 = p3 + Offset.fromDirection(a3 + quarter, length2);
  final Offset h4 = p4 + Offset.fromDirection(a4 - quarter, length2);

  return Path()
    ..moveTo(p1.dx, p1.dy)
    ..cubicTo(h1.dx, h1.dy, h3.dx, h3.dy, p3.dx, p3.dy)
    ..lineTo(p4.dx, p4.dy)
    ..cubicTo(h4.dx, h4.dy, h2.dx, h2.dy, p2.dx, p2.dy)
    ..close();
}
