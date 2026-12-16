import 'package:flutter/widgets.dart';

/// An action shown as a bubble when the center button is opened.
@immutable
class GooeyNavAction {
  /// Creates an action bubble.
  const GooeyNavAction({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  /// Icon shown inside the bubble.
  final IconData icon;

  /// Name announced by screen readers.
  final String label;

  /// Called when the bubble is tapped.
  final VoidCallback onPressed;
}
