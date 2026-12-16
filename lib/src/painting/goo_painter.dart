import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../animation/goo_timeline.dart';
import '../gooey_nav_style.dart';
import 'metaball.dart';

/// Paints [path] with a glow and a gradient.
void paintLiquid(
  Canvas canvas,
  Path path,
  Gradient gradient,
  GooeyNavStyle style, {
  double opacity = 1,
}) {
  final Rect bounds = path.getBounds();
  if (bounds.isEmpty) return;
  if (style.glowRadius > 0) {
    canvas.drawPath(
      path.shift(const Offset(0, 4)),
      Paint()
        ..color = style.glowColor.withValues(alpha: style.glowColor.a * opacity)
        ..maskFilter =
            MaskFilter.blur(BlurStyle.normal, style.glowRadius * 0.6),
    );
  }
  canvas.drawPath(
    path,
    Paint()
      ..color = Color.fromRGBO(0, 0, 0, opacity)
      ..shader = gradient.createShader(bounds),
  );
}

/// Paints one frame of the liquid, centered on the middle of the canvas.
class GooPainter extends CustomPainter {
  /// Creates the painter.
  const GooPainter({
    required this.frame,
    required this.style,
    this.opacity = 1,
  });

  /// What to paint.
  final GooFrame frame;

  /// Colors and gooeyness.
  final GooeyNavStyle style;

  /// Opacity of the whole liquid.
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    Path? liquid;
    void add(Path part) {
      liquid = liquid == null
          ? part
          : Path.combine(PathOperation.union, liquid!, part);
    }

    for (final GooCircle circle in frame.circles) {
      add(Path()
        ..addOval(
          Rect.fromCircle(center: circle.center, radius: circle.radius),
        ));
    }
    for (final GooLink link in frame.links) {
      final Path? neck = metaballBridge(
        link.from.center,
        link.from.radius,
        link.to.center,
        link.to.radius,
        spread: style.gooeyness.clamp(0.0, 1.0),
        maxDistance: (link.from.radius + link.to.radius) * style.gooeyStretch,
      );
      if (neck != null) add(neck);
    }
    if (liquid == null) return;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    paintLiquid(
      canvas,
      liquid!,
      style.bubbleGradient ?? style.fabGradient,
      style,
      opacity: opacity,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(GooPainter oldDelegate) => true;
}

/// The ring and soft flash that pulse around the button when tapped.
class RipplePainter extends CustomPainter {
  /// Creates the painter.
  const RipplePainter({
    required this.progress,
    required this.radius,
    required this.style,
  });

  /// From 0 to 1.
  final double progress;

  /// Radius of the button.
  final double radius;

  /// Colors.
  final GooeyNavStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final Offset center = size.center(Offset.zero);
    final double strength = math.sin(progress * math.pi);

    final Rect halo = Rect.fromCircle(center: center, radius: radius * 4);
    canvas.drawCircle(
      center,
      radius * 4,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            style.glowColor.withValues(alpha: 0.22 * strength),
            style.glowColor.withValues(alpha: 0),
          ],
        ).createShader(halo),
    );

    // Contracts onto the button, then expands again.
    final double scale = 1.05 + 0.75 * (2 * progress - 1).abs();
    canvas.drawCircle(
      center,
      radius * scale,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8 + 1.4 * strength
        ..color = style.rippleColor.withValues(alpha: strength),
    );
  }

  @override
  bool shouldRepaint(RipplePainter oldDelegate) =>
      progress != oldDelegate.progress ||
      radius != oldDelegate.radius ||
      style != oldDelegate.style;
}

/// A thin plus sign, used when no custom icon is given.
class PlusPainter extends CustomPainter {
  /// Creates the painter.
  const PlusPainter(this.color);

  /// Stroke color.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double arm = size.shortestSide * 0.19;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c - Offset(arm, 0), c + Offset(arm, 0), paint);
    canvas.drawLine(c - Offset(0, arm), c + Offset(0, arm), paint);
  }

  @override
  bool shouldRepaint(PlusPainter oldDelegate) => color != oldDelegate.color;
}
