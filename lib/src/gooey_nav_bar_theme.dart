import 'package:flutter/widgets.dart';

import 'gooey_nav_style.dart';

/// Provides a [GooeyNavStyle] to every `GooeyNavBar` below it.
///
/// A style passed directly to a `GooeyNavBar` takes precedence.
class GooeyNavBarTheme extends InheritedTheme {
  /// Creates a theme for the bars in [child].
  const GooeyNavBarTheme({
    super.key,
    required this.data,
    required super.child,
  });

  /// The style shared with descendants.
  final GooeyNavStyle data;

  /// The closest style above [context], if any.
  static GooeyNavStyle? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GooeyNavBarTheme>()?.data;

  @override
  bool updateShouldNotify(GooeyNavBarTheme oldWidget) => data != oldWidget.data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      GooeyNavBarTheme(data: data, child: child);
}
