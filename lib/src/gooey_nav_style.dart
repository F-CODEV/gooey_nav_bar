import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

const LinearGradient _pink = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: <Color>[Color(0xFFFF7CCF), Color(0xFFF76BD8)],
);

/// The look and motion of a `GooeyNavBar`.
///
/// Every value has a default, so override only what you need:
///
/// ```dart
/// const GooeyNavStyle(barColor: Color(0xFF202124), gooeyness: 0.7)
/// ```
@immutable
class GooeyNavStyle {
  /// Creates a style.
  const GooeyNavStyle({
    this.barColor = const Color(0xFF58429C),
    this.barGradient,
    this.barHeight = 68,
    this.barMargin = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.barRadius = 32,
    this.barCurvature = 4,
    this.barShadows = const <BoxShadow>[],
    this.notchMargin = 9,
    this.notchSmoothness = 14,
    this.notchDepthOffset = 8,
    this.fabSize = 52,
    this.fabGradient = _pink,
    this.fabOpenColor = const Color(0xFF3E2E78),
    this.fabBorderColor = const Color(0xFF5E49A8),
    this.fabBorderWidth = 1.5,
    this.fabIconColor = const Color(0xFFFFFFFF),
    this.fabOpenIconColor,
    this.fabOpenTurns = 0.125,
    this.bubbleSize = 64,
    this.bubbleGradient,
    this.bubbleIconColor = const Color(0xFFFFFFFF),
    this.bubbleIconSize = 26,
    this.glowColor = const Color(0x80F56AD8),
    this.glowRadius = 16,
    this.arcSpacing = 108,
    this.arcHeight = 82,
    this.arcDrop = 12,
    this.gooeyness = 0.5,
    this.gooeyStretch = 2.2,
    this.activeItemColor = const Color(0xFFFFFFFF),
    this.inactiveItemColor = const Color(0xFF9F86E0),
    this.itemIconSize = 26,
    this.pressedScale = 0.85,
    this.openDuration = const Duration(milliseconds: 900),
    this.closeDuration = const Duration(milliseconds: 800),
    this.travelCurve = Curves.easeInOutSine,
    this.showRipple = true,
    this.rippleColor = const Color(0xFFFFFFFF),
    this.enableHaptics = true,
  });

  /// Fill color of the bar. Ignored when [barGradient] is set.
  final Color barColor;

  /// Gradient fill of the bar.
  final Gradient? barGradient;

  /// Height of the bar.
  final double barHeight;

  /// Space around the bar, added on top of the bottom safe area.
  final EdgeInsets barMargin;

  /// Corner radius of the bar.
  final double barRadius;

  /// How much the top and bottom edges bulge at the center. 0 is flat.
  final double barCurvature;

  /// Shadows cast by the bar.
  final List<BoxShadow> barShadows;

  /// Gap between the center button and the notch around it.
  final double notchMargin;

  /// Width of the rounded shoulders of the notch.
  final double notchSmoothness;

  /// Distance from the top of the bar down to the center of the button.
  final double notchDepthOffset;

  /// Diameter of the center button.
  final double fabSize;

  /// Fill of the center button while closed.
  final Gradient fabGradient;

  /// Fill of the center button while open.
  final Color fabOpenColor;

  /// Border of the center button while open.
  final Color fabBorderColor;

  /// Border width of the center button while open.
  final double fabBorderWidth;

  /// Color of the plus icon (and of a custom `fabIcon`).
  final Color fabIconColor;

  /// Color of that icon while open. Defaults to [fabIconColor]; set it when
  /// [fabOpenColor] is light.
  final Color? fabOpenIconColor;

  /// Rotation of the icon when open, in turns. 0.125 turns a plus into a cross.
  final double fabOpenTurns;

  /// Diameter of the action bubbles.
  final double bubbleSize;

  /// Fill of the liquid bubbles. Defaults to [fabGradient].
  final Gradient? bubbleGradient;

  /// Icon color inside the bubbles.
  final Color bubbleIconColor;

  /// Icon size inside the bubbles.
  final double bubbleIconSize;

  /// Color of the glow under the button and bubbles.
  final Color glowColor;

  /// Blur radius of the glow. 0 disables it.
  final double glowRadius;

  /// Horizontal distance between bubbles. Shrinks on narrow screens.
  final double arcSpacing;

  /// How high the middle of the bubble arc is, measured from the button.
  final double arcHeight;

  /// How much lower the outermost bubbles sit than the middle of the arc.
  final double arcDrop;

  /// Thickness of the liquid necks, from 0 (thin) to 1 (thick).
  final double gooeyness;

  /// How far a neck stretches before it snaps, relative to the circle sizes.
  final double gooeyStretch;

  /// Icon color of the selected item.
  final Color activeItemColor;

  /// Icon color of the other items.
  final Color inactiveItemColor;

  /// Icon size of the items.
  final double itemIconSize;

  /// Scale of items and bubbles while pressed. 1 disables the effect.
  final double pressedScale;

  /// Duration of the opening animation.
  final Duration openDuration;

  /// Duration of the closing animation.
  final Duration closeDuration;

  /// Easing of the liquid as it travels along the arc.
  final Curve travelCurve;

  /// Whether a ring pulses around the button when it is tapped.
  final bool showRipple;

  /// Color of that ring.
  final Color rippleColor;

  /// Whether taps produce a light haptic.
  final bool enableHaptics;

  /// Returns a copy with the given values replaced.
  GooeyNavStyle copyWith({
    Color? barColor,
    Gradient? barGradient,
    double? barHeight,
    EdgeInsets? barMargin,
    double? barRadius,
    double? barCurvature,
    List<BoxShadow>? barShadows,
    double? notchMargin,
    double? notchSmoothness,
    double? notchDepthOffset,
    double? fabSize,
    Gradient? fabGradient,
    Color? fabOpenColor,
    Color? fabBorderColor,
    double? fabBorderWidth,
    Color? fabIconColor,
    Color? fabOpenIconColor,
    double? fabOpenTurns,
    double? bubbleSize,
    Gradient? bubbleGradient,
    Color? bubbleIconColor,
    double? bubbleIconSize,
    Color? glowColor,
    double? glowRadius,
    double? arcSpacing,
    double? arcHeight,
    double? arcDrop,
    double? gooeyness,
    double? gooeyStretch,
    Color? activeItemColor,
    Color? inactiveItemColor,
    double? itemIconSize,
    double? pressedScale,
    Duration? openDuration,
    Duration? closeDuration,
    Curve? travelCurve,
    bool? showRipple,
    Color? rippleColor,
    bool? enableHaptics,
  }) {
    return GooeyNavStyle(
      barColor: barColor ?? this.barColor,
      barGradient: barGradient ?? this.barGradient,
      barHeight: barHeight ?? this.barHeight,
      barMargin: barMargin ?? this.barMargin,
      barRadius: barRadius ?? this.barRadius,
      barCurvature: barCurvature ?? this.barCurvature,
      barShadows: barShadows ?? this.barShadows,
      notchMargin: notchMargin ?? this.notchMargin,
      notchSmoothness: notchSmoothness ?? this.notchSmoothness,
      notchDepthOffset: notchDepthOffset ?? this.notchDepthOffset,
      fabSize: fabSize ?? this.fabSize,
      fabGradient: fabGradient ?? this.fabGradient,
      fabOpenColor: fabOpenColor ?? this.fabOpenColor,
      fabBorderColor: fabBorderColor ?? this.fabBorderColor,
      fabBorderWidth: fabBorderWidth ?? this.fabBorderWidth,
      fabIconColor: fabIconColor ?? this.fabIconColor,
      fabOpenIconColor: fabOpenIconColor ?? this.fabOpenIconColor,
      fabOpenTurns: fabOpenTurns ?? this.fabOpenTurns,
      bubbleSize: bubbleSize ?? this.bubbleSize,
      bubbleGradient: bubbleGradient ?? this.bubbleGradient,
      bubbleIconColor: bubbleIconColor ?? this.bubbleIconColor,
      bubbleIconSize: bubbleIconSize ?? this.bubbleIconSize,
      glowColor: glowColor ?? this.glowColor,
      glowRadius: glowRadius ?? this.glowRadius,
      arcSpacing: arcSpacing ?? this.arcSpacing,
      arcHeight: arcHeight ?? this.arcHeight,
      arcDrop: arcDrop ?? this.arcDrop,
      gooeyness: gooeyness ?? this.gooeyness,
      gooeyStretch: gooeyStretch ?? this.gooeyStretch,
      activeItemColor: activeItemColor ?? this.activeItemColor,
      inactiveItemColor: inactiveItemColor ?? this.inactiveItemColor,
      itemIconSize: itemIconSize ?? this.itemIconSize,
      pressedScale: pressedScale ?? this.pressedScale,
      openDuration: openDuration ?? this.openDuration,
      closeDuration: closeDuration ?? this.closeDuration,
      travelCurve: travelCurve ?? this.travelCurve,
      showRipple: showRipple ?? this.showRipple,
      rippleColor: rippleColor ?? this.rippleColor,
      enableHaptics: enableHaptics ?? this.enableHaptics,
    );
  }

  /// Interpolates between two styles, for animated theme changes.
  static GooeyNavStyle lerp(GooeyNavStyle a, GooeyNavStyle b, double t) {
    return GooeyNavStyle(
      barColor: Color.lerp(a.barColor, b.barColor, t)!,
      barGradient: Gradient.lerp(a.barGradient, b.barGradient, t),
      barHeight: lerpDouble(a.barHeight, b.barHeight, t)!,
      barMargin: EdgeInsets.lerp(a.barMargin, b.barMargin, t)!,
      barRadius: lerpDouble(a.barRadius, b.barRadius, t)!,
      barCurvature: lerpDouble(a.barCurvature, b.barCurvature, t)!,
      barShadows: BoxShadow.lerpList(a.barShadows, b.barShadows, t)!,
      notchMargin: lerpDouble(a.notchMargin, b.notchMargin, t)!,
      notchSmoothness: lerpDouble(a.notchSmoothness, b.notchSmoothness, t)!,
      notchDepthOffset: lerpDouble(a.notchDepthOffset, b.notchDepthOffset, t)!,
      fabSize: lerpDouble(a.fabSize, b.fabSize, t)!,
      fabGradient: Gradient.lerp(a.fabGradient, b.fabGradient, t)!,
      fabOpenColor: Color.lerp(a.fabOpenColor, b.fabOpenColor, t)!,
      fabBorderColor: Color.lerp(a.fabBorderColor, b.fabBorderColor, t)!,
      fabBorderWidth: lerpDouble(a.fabBorderWidth, b.fabBorderWidth, t)!,
      fabIconColor: Color.lerp(a.fabIconColor, b.fabIconColor, t)!,
      fabOpenIconColor: Color.lerp(
        a.fabOpenIconColor ?? a.fabIconColor,
        b.fabOpenIconColor ?? b.fabIconColor,
        t,
      ),
      fabOpenTurns: lerpDouble(a.fabOpenTurns, b.fabOpenTurns, t)!,
      bubbleSize: lerpDouble(a.bubbleSize, b.bubbleSize, t)!,
      bubbleGradient: Gradient.lerp(a.bubbleGradient, b.bubbleGradient, t),
      bubbleIconColor: Color.lerp(a.bubbleIconColor, b.bubbleIconColor, t)!,
      bubbleIconSize: lerpDouble(a.bubbleIconSize, b.bubbleIconSize, t)!,
      glowColor: Color.lerp(a.glowColor, b.glowColor, t)!,
      glowRadius: lerpDouble(a.glowRadius, b.glowRadius, t)!,
      arcSpacing: lerpDouble(a.arcSpacing, b.arcSpacing, t)!,
      arcHeight: lerpDouble(a.arcHeight, b.arcHeight, t)!,
      arcDrop: lerpDouble(a.arcDrop, b.arcDrop, t)!,
      gooeyness: lerpDouble(a.gooeyness, b.gooeyness, t)!,
      gooeyStretch: lerpDouble(a.gooeyStretch, b.gooeyStretch, t)!,
      activeItemColor: Color.lerp(a.activeItemColor, b.activeItemColor, t)!,
      inactiveItemColor:
          Color.lerp(a.inactiveItemColor, b.inactiveItemColor, t)!,
      itemIconSize: lerpDouble(a.itemIconSize, b.itemIconSize, t)!,
      pressedScale: lerpDouble(a.pressedScale, b.pressedScale, t)!,
      openDuration: t < 0.5 ? a.openDuration : b.openDuration,
      closeDuration: t < 0.5 ? a.closeDuration : b.closeDuration,
      travelCurve: t < 0.5 ? a.travelCurve : b.travelCurve,
      showRipple: t < 0.5 ? a.showRipple : b.showRipple,
      rippleColor: Color.lerp(a.rippleColor, b.rippleColor, t)!,
      enableHaptics: t < 0.5 ? a.enableHaptics : b.enableHaptics,
    );
  }

  List<Object?> get _values => <Object?>[
        barColor,
        barGradient,
        barHeight,
        barMargin,
        barRadius,
        barCurvature,
        notchMargin,
        notchSmoothness,
        notchDepthOffset,
        fabSize,
        fabGradient,
        fabOpenColor,
        fabBorderColor,
        fabBorderWidth,
        fabIconColor,
        fabOpenIconColor,
        fabOpenTurns,
        bubbleSize,
        bubbleGradient,
        bubbleIconColor,
        bubbleIconSize,
        glowColor,
        glowRadius,
        arcSpacing,
        arcHeight,
        arcDrop,
        gooeyness,
        gooeyStretch,
        activeItemColor,
        inactiveItemColor,
        itemIconSize,
        pressedScale,
        openDuration,
        closeDuration,
        travelCurve,
        showRipple,
        rippleColor,
        enableHaptics,
      ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GooeyNavStyle &&
          listEquals(barShadows, other.barShadows) &&
          listEquals(_values, other._values);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(barShadows),
        Object.hashAll(_values),
      );
}
