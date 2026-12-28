import 'package:flutter/widgets.dart';

/// A destination shown in the bar, at one side of the center button.
@immutable
class GooeyNavItem {
  /// Creates a destination.
  const GooeyNavItem({
    required this.icon,
    required this.label,
    this.activeIcon,
    this.iconBuilder,
  });

  /// Icon shown while the item is not selected.
  final IconData icon;

  /// Icon shown while the item is selected. Defaults to [icon].
  final IconData? activeIcon;

  /// Name announced by screen readers.
  final String label;

  /// Wraps the icon, for example with a badge. The returned widget should keep
  /// the size of `icon`.
  ///
  /// Screen readers only hear [label], so put there anything the wrapper adds:
  ///
  /// ```dart
  /// GooeyNavItem(
  ///   icon: Icons.mail_outline,
  ///   label: 'Messages, $unread unread',
  ///   iconBuilder: (context, icon) => Badge(label: Text('$unread'), child: icon),
  /// )
  /// ```
  final Widget Function(BuildContext context, Widget icon)? iconBuilder;
}
