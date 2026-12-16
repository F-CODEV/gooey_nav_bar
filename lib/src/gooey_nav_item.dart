import 'package:flutter/widgets.dart';

/// A destination shown in the bar, at one side of the center button.
@immutable
class GooeyNavItem {
  /// Creates a destination.
  const GooeyNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
  });

  /// Icon shown while the item is not selected.
  final IconData icon;

  /// Icon shown while the item is selected. Defaults to [icon].
  final IconData? activeIcon;

  /// Name announced by screen readers.
  final String label;
}
