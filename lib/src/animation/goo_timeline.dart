import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/animation.dart';

/// A circle of liquid.
class GooCircle {
  /// Creates a circle.
  const GooCircle(this.center, this.radius);

  /// Center, relative to the button.
  final Offset center;

  /// Radius.
  final double radius;
}

/// Two circles that may be joined by a neck.
class GooLink {
  /// Creates a link.
  const GooLink(this.from, this.to);

  /// First circle.
  final GooCircle from;

  /// Second circle.
  final GooCircle to;
}

/// Everything to draw at one instant of the animation.
class GooFrame {
  /// Creates a frame.
  const GooFrame({
    required this.circles,
    required this.links,
    required this.reveals,
  });

  /// Liquid circles.
  final List<GooCircle> circles;

  /// Circles that may be joined.
  final List<GooLink> links;

  /// Icon visibility of each bubble, from 0 to 1.
  final List<double> reveals;
}

/// Maps the animation value to the shape of the liquid.
///
/// A leading blob travels from the button along the arc, leaving one bubble at
/// each destination. A shrinking source drop stays near the button. Playing it
/// backwards collects the bubbles again.
class GooTimeline {
  /// Creates a timeline for bubbles at [destinations].
  GooTimeline({
    required this.destinations,
    required this.sourceRadius,
    required this.bubbleRadius,
    this.curve = Curves.easeInOutSine,
  }) : assert(destinations.isNotEmpty) {
    var from = Offset.zero;
    var length = 0.0;
    for (final Offset point in destinations) {
      length += (point - from).distance;
      _cumulative.add(length);
      from = point;
    }
    for (final double distance in _cumulative) {
      _arrivals.add(_timeAt(distance));
    }
  }

  /// Where each bubble ends up, relative to the button.
  final List<Offset> destinations;

  /// Radius of the button.
  final double sourceRadius;

  /// Radius of a settled bubble.
  final double bubbleRadius;

  /// Easing of the travel.
  final Curve curve;

  static const double _start = 0.08;
  static const double _end = 0.78;
  static const double _sourceGone = 0.93;

  final List<double> _cumulative = <double>[];
  final List<double> _arrivals = <double>[];

  double get _total => _cumulative.last;

  double _travelled(double t) {
    final double p = ((t - _start) / (_end - _start)).clamp(0.0, 1.0);
    return curve.transform(p) * _total;
  }

  // Inverse of _travelled, by bisection.
  double _timeAt(double distance) {
    var low = _start;
    var high = _end;
    for (var i = 0; i < 24; i++) {
      final double mid = (low + high) / 2;
      if (_travelled(mid) < distance - 1e-6) {
        low = mid;
      } else {
        high = mid;
      }
    }
    return high;
  }

  Offset _pointAt(double distance) {
    var from = Offset.zero;
    var start = 0.0;
    for (var i = 0; i < destinations.length; i++) {
      if (distance <= _cumulative[i]) {
        final double length = _cumulative[i] - start;
        if (length == 0) return destinations[i];
        return Offset.lerp(from, destinations[i], (distance - start) / length)!;
      }
      from = destinations[i];
      start = _cumulative[i];
    }
    return destinations.last;
  }

  /// The liquid at animation value [t], from 0 (closed) to 1 (open).
  GooFrame frame(double t) {
    final int count = destinations.length;
    final double travelled = _travelled(t);
    final double progress = _total == 0 ? 1 : travelled / _total;
    final Offset head = _pointAt(travelled);
    final bool arrivedAll = t >= _arrivals.last;

    final circles = <GooCircle>[];
    final links = <GooLink>[];

    final deposited = <GooCircle>[];
    for (var i = 0; i < count; i++) {
      if (t < _arrivals[i]) break;
      // A damped wobble after the bubble lands.
      final double s = ((t - _arrivals[i]) / 0.2).clamp(0.0, 1.0);
      final double wobble = 0.09 * math.sin(s * 2 * math.pi) * (1 - s);
      deposited.add(
        GooCircle(destinations[i], bubbleRadius * (1 + wobble)),
      );
    }
    circles.addAll(deposited);

    GooCircle? leader;
    if (!arrivedAll && t > _start) {
      final double grow = _cumulative.first == 0
          ? 1
          : (travelled / _cumulative.first).clamp(0.0, 1.0);
      leader = GooCircle(
        head,
        lerpDouble(sourceRadius, bubbleRadius, grow)!,
      );
      circles.add(leader);
    }

    // The source drop: shrinks while the leader travels, then vanishes.
    final double sourceScale = t <= _end
        ? 1 - 0.75 * progress
        : 0.25 * (1 - ((t - _end) / (_sourceGone - _end)).clamp(0.0, 1.0));
    final source =
        GooCircle(head * 0.25 * progress, sourceRadius * sourceScale);
    if (source.radius > 0) {
      // Drip from the closest liquid, until the drop breaks free.
      if (progress < 0.85) {
        GooCircle? target;
        var closest = double.infinity;
        for (final GooCircle circle in circles) {
          final double gap =
              (circle.center - source.center).distance - circle.radius;
          if (gap < closest) {
            closest = gap;
            target = circle;
          }
        }
        if (target != null) links.add(GooLink(source, target));
      }
      circles.add(source);
    }

    // Each bubble stays joined to the next one until the liquid has moved on.
    for (var i = 0; i < deposited.length && i < count - 1; i++) {
      final double segment = _cumulative[i + 1] - _cumulative[i];
      if (travelled - _cumulative[i] >= segment * 0.85) continue;
      final GooCircle? next =
          i + 1 < deposited.length ? deposited[i + 1] : leader;
      if (next != null) links.add(GooLink(deposited[i], next));
    }

    return GooFrame(
      circles: circles,
      links: links,
      reveals: <double>[
        for (var i = 0; i < count; i++)
          ((t - _arrivals[i] - 0.02) / 0.12).clamp(0.0, 1.0),
      ],
    );
  }
}
