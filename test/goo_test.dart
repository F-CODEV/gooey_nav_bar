import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_nav_bar/src/animation/goo_timeline.dart';
import 'package:gooey_nav_bar/src/painting/metaball.dart';

void main() {
  group('metaballBridge', () {
    Path? bridge(double distance) => metaballBridge(
          Offset.zero,
          20,
          Offset(distance, 0),
          20,
          maxDistance: 80,
        );

    test('joins circles that are near', () {
      final Rect bounds = bridge(60)!.getBounds();
      expect(bounds.center.dx, closeTo(30, 0.01));
      expect(bounds.center.dy, closeTo(0, 0.01));
    });

    test('snaps beyond maxDistance', () => expect(bridge(81), isNull));

    test('ignores a circle inside another', () {
      expect(
        metaballBridge(Offset.zero, 30, const Offset(5, 0), 10,
            maxDistance: 80),
        isNull,
      );
    });
  });

  group('GooTimeline', () {
    const destinations = <Offset>[
      Offset(-108, -70),
      Offset(0, -82),
      Offset(108, -70),
    ];
    final timeline = GooTimeline(
      destinations: destinations,
      sourceRadius: 26,
      bubbleRadius: 32,
    );

    test('starts as a single drop on the button', () {
      final GooFrame frame = timeline.frame(0);
      expect(frame.circles.single.center, Offset.zero);
      expect(frame.circles.single.radius, 26);
      expect(frame.reveals, <double>[0, 0, 0]);
    });

    test('ends with separate bubbles at their destinations', () {
      final GooFrame frame = timeline.frame(1);
      expect(frame.circles.map((c) => c.center), destinations);
      expect(
        frame.circles.map((c) => c.radius),
        everyElement(closeTo(32, 0.01)),
      );
      expect(frame.links, isEmpty);
      expect(frame.reveals, <double>[1, 1, 1]);
    });

    test('releases the bubbles from left to right', () {
      var previous = <double>[0, 0, 0];
      for (var t = 0.0; t <= 1; t += 0.05) {
        final List<double> reveals = timeline.frame(t).reveals;
        expect(reveals[0], greaterThanOrEqualTo(reveals[1]));
        expect(reveals[1], greaterThanOrEqualTo(reveals[2]));
        for (var i = 0; i < 3; i++) {
          expect(reveals[i], greaterThanOrEqualTo(previous[i]));
        }
        previous = reveals;
      }
    });
  });
}
