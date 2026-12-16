import 'package:flutter/foundation.dart';

/// Opens and closes the action bubbles of a `GooeyNavBar` from code.
///
/// The [value] is `true` while the bubbles are open. Dispose the controller
/// when you no longer need it.
class GooeyNavController extends ValueNotifier<bool> {
  /// Creates a controller, closed unless [isOpen] is `true`.
  GooeyNavController({bool isOpen = false}) : super(isOpen);

  /// Whether the action bubbles are open (or opening).
  bool get isOpen => value;

  /// Opens the action bubbles.
  void open() => value = true;

  /// Closes the action bubbles.
  void close() => value = false;

  /// Opens the bubbles if closed, closes them if open.
  void toggle() => value = !value;
}
