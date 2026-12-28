import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'animation/goo_timeline.dart';
import 'gooey_nav_action.dart';
import 'gooey_nav_bar_theme.dart';
import 'gooey_nav_controller.dart';
import 'gooey_nav_item.dart';
import 'gooey_nav_style.dart';
import 'painting/bar_painter.dart';
import 'painting/goo_painter.dart';

/// A bottom navigation bar whose center button splits into liquid action
/// bubbles.
///
/// While the bubbles are open, going back closes them instead of leaving the
/// page.
///
/// Use it as `Scaffold.bottomNavigationBar` (with `extendBody: true` to show
/// your content behind it). It needs an [Overlay] above it, which any app
/// widget provides.
///
/// ```dart
/// GooeyNavBar(
///   currentIndex: index,
///   onItemTap: (i) => setState(() => index = i),
///   items: const [
///     GooeyNavItem(icon: Icons.calendar_today, label: 'Agenda'),
///     GooeyNavItem(icon: Icons.group, label: 'People'),
///   ],
///   actions: [
///     GooeyNavAction(icon: Icons.videocam, label: 'Video', onPressed: call),
///   ],
/// )
/// ```
class GooeyNavBar extends StatefulWidget {
  /// Creates the bar.
  const GooeyNavBar({
    super.key,
    required this.items,
    required this.actions,
    required this.currentIndex,
    required this.onItemTap,
    this.style,
    this.controller,
    this.onOpenChanged,
    this.fabIcon,
    this.closeOnActionTap = true,
    this.closeOnTapOutside = true,
    this.openSemanticLabel = 'Open actions',
    this.closeSemanticLabel = 'Close actions',
  })  : assert(
          items.length % 2 == 0 && items.length <= 6,
          'Use 0, 2, 4 or 6 items: half go on each side of the button.',
        ),
        assert(
          actions.length >= 1 && actions.length <= 5,
          'Use from 1 to 5 actions.',
        ),
        assert(
          currentIndex >= 0 &&
              (currentIndex < items.length || items.length == 0),
          'currentIndex is out of range.',
        );

  /// Destinations, split evenly at both sides of the center button.
  final List<GooeyNavItem> items;

  /// Bubbles released by the center button, from left to right.
  final List<GooeyNavAction> actions;

  /// Index of the selected item.
  final int currentIndex;

  /// Called with the index of a tapped item.
  final ValueChanged<int> onItemTap;

  /// Look and motion. Defaults to the closest [GooeyNavBarTheme], then to
  /// `const GooeyNavStyle()`.
  final GooeyNavStyle? style;

  /// Opens and closes the bubbles from code.
  final GooeyNavController? controller;

  /// Called when the bubbles start opening (`true`) or closing (`false`).
  final ValueChanged<bool>? onOpenChanged;

  /// Replaces the plus icon of the center button. It rotates when opening.
  final Widget? fabIcon;

  /// Whether tapping a bubble closes the bubbles.
  final bool closeOnActionTap;

  /// Whether tapping outside the bar and bubbles closes them. The tap still
  /// reaches whatever is underneath.
  final bool closeOnTapOutside;

  /// Screen reader label of the center button while closed.
  final String openSemanticLabel;

  /// Screen reader label of the center button while open.
  final String closeSemanticLabel;

  @override
  State<GooeyNavBar> createState() => _GooeyNavBarState();
}

class _GooeyNavBarState extends State<GooeyNavBar>
    with TickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    // Reduced motion is handled here with a plain fade.
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_onStatus);

  late final AnimationController _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  final OverlayPortalController _portal = OverlayPortalController();
  final LayerLink _link = LayerLink();
  final Object _tapGroup = Object();

  GooeyNavController? _ownController;
  GooeyNavController get _controller =>
      widget.controller ?? (_ownController ??= GooeyNavController());

  GooeyNavStyle _style = const GooeyNavStyle();
  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onOpenChanged);
    if (_controller.isOpen) {
      _open.value = 1;
      _portal.show();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateStyle();
  }

  @override
  void didUpdateWidget(GooeyNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final GooeyNavController? old = oldWidget.controller ?? _ownController;
      old?.removeListener(_onOpenChanged);
      // Keep the current state when switching between controllers.
      _controller.addListener(_onOpenChanged);
      if (_controller.isOpen != (old?.isOpen ?? false)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _onOpenChanged();
        });
      }
    }
    _updateStyle();
  }

  void _updateStyle() {
    _style = widget.style ??
        GooeyNavBarTheme.maybeOf(context) ??
        const GooeyNavStyle();
    _reducedMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    const fade = Duration(milliseconds: 200);
    _open
      ..duration = _reducedMotion ? fade : _style.openDuration
      ..reverseDuration = _reducedMotion ? fade : _style.closeDuration;
  }

  @override
  void dispose() {
    (widget.controller ?? _ownController)?.removeListener(_onOpenChanged);
    _ownController?.dispose();
    _open.dispose();
    _ripple.dispose();
    super.dispose();
  }

  void _onOpenChanged() {
    final bool isOpen = _controller.isOpen;
    if (isOpen) {
      _portal.show();
      _open.forward();
    } else {
      _open.reverse();
    }
    if (_style.showRipple && !_reducedMotion) _ripple.forward(from: 0);
    widget.onOpenChanged?.call(isOpen);
    setState(() {});
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && _portal.isShowing) {
      _portal.hide();
    }
  }

  void _haptic() {
    if (_style.enableHaptics) HapticFeedback.lightImpact();
  }

  void _toggle() {
    _haptic();
    _controller.toggle();
  }

  void _selectItem(int index) {
    _haptic();
    _controller.close();
    widget.onItemTap(index);
  }

  void _runAction(GooeyNavAction action) {
    _haptic();
    if (widget.closeOnActionTap) _controller.close();
    action.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    final GooeyNavStyle style = _style;
    final double safeBottom = MediaQuery.maybePaddingOf(context)?.bottom ?? 0;
    final EdgeInsets margin = style.barMargin;
    // How far the button sticks out above the bar.
    final double overhang =
        math.max(0, style.fabSize / 2 - style.notchDepthOffset);
    final double barTop = margin.top + overhang;
    final double height = barTop + style.barHeight + margin.bottom + safeBottom;

    // While open, going back closes the bubbles instead of leaving the page.
    return PopScope<Object?>(
      canPop: !_controller.isOpen,
      onPopInvokedWithResult: (bool didPop, _) {
        if (!didPop) _controller.close();
      },
      child: _buildAnchor(style, margin, barTop, height),
    );
  }

  Widget _buildAnchor(
    GooeyNavStyle style,
    EdgeInsets margin,
    double barTop,
    double height,
  ) {
    return OverlayPortal(
      controller: _portal,
      overlayChildBuilder: _buildOverlay,
      child: TapRegion(
        groupId: _tapGroup,
        onTapOutside: (_) {
          if (widget.closeOnTapOutside) _controller.close();
        },
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned(
                left: margin.left,
                right: margin.right,
                top: barTop,
                height: style.barHeight,
                child: CustomPaint(
                  painter: BarPainter(style),
                  child: _buildItems(style),
                ),
              ),
              Positioned(
                left: margin.left,
                right: margin.right,
                top: barTop + style.notchDepthOffset - style.fabSize / 2,
                height: style.fabSize,
                child: Center(
                  child: CompositedTransformTarget(
                    link: _link,
                    child: _buildButton(style),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItems(GooeyNavStyle style) {
    final int half = widget.items.length ~/ 2;
    Widget side(int from) => Expanded(
          child: Row(
            children: <Widget>[
              for (var i = from; i < from + half; i++)
                Expanded(child: _buildItem(i, style)),
            ],
          ),
        );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: style.barRadius * 0.35),
      child: Row(
        children: <Widget>[
          side(0),
          SizedBox(width: style.fabSize + style.notchMargin * 2),
          side(half),
        ],
      ),
    );
  }

  Widget _buildItem(int index, GooeyNavStyle style) {
    final GooeyNavItem item = widget.items[index];
    final bool selected = index == widget.currentIndex;
    final Widget icon = TweenAnimationBuilder<Color?>(
      tween: ColorTween(
        end: selected ? style.activeItemColor : style.inactiveItemColor,
      ),
      duration: const Duration(milliseconds: 200),
      builder: (_, Color? color, __) => Icon(
        selected ? item.activeIcon ?? item.icon : item.icon,
        size: style.itemIconSize,
        color: color,
      ),
    );
    final Widget Function(BuildContext, Widget)? wrap = item.iconBuilder;
    return _Pressable(
      label: item.label,
      selected: selected,
      pressedScale: style.pressedScale,
      focusColor: style.activeItemColor,
      onTap: () => _selectItem(index),
      child: Center(
        child: wrap == null
            ? icon
            : Builder(builder: (BuildContext context) => wrap(context, icon)),
      ),
    );
  }

  /// The center icon, [progress] going from closed (0) to open (1).
  Widget _buildIcon(GooeyNavStyle style, double progress) {
    final Color color = Color.lerp(
      style.fabIconColor,
      style.fabOpenIconColor ?? style.fabIconColor,
      progress,
    )!;
    return Transform.rotate(
      angle: style.fabOpenTurns * progress * 2 * math.pi,
      child: widget.fabIcon != null
          ? IconTheme(
              data: IconThemeData(color: color),
              child: widget.fabIcon!,
            )
          : CustomPaint(
              size: Size.square(style.fabSize),
              painter: PlusPainter(color),
            ),
    );
  }

  Widget _buildButton(GooeyNavStyle style) {
    return _Pressable(
      label: _controller.isOpen
          ? widget.closeSemanticLabel
          : widget.openSemanticLabel,
      pressedScale: style.pressedScale,
      focusColor: style.fabIconColor,
      onTap: _toggle,
      child: SizedBox.square(
        dimension: style.fabSize,
        child: AnimatedBuilder(
          animation: _open,
          builder: (_, __) {
            // While animating, the overlay paints the liquid and the icon.
            if (!_open.isDismissed) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: style.fabOpenColor,
                  border: Border.all(
                    color: style.fabBorderColor,
                    width: style.fabBorderWidth,
                  ),
                ),
              );
            }
            return CustomPaint(
              painter: _ClosedButtonPainter(style),
              child: Center(child: _buildIcon(style, 0)),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOverlay(BuildContext context) {
    final GooeyNavStyle style = _style;
    final int count = widget.actions.length;
    final double screenWidth = MediaQuery.maybeSizeOf(context)?.width ?? 400;

    // Fit the arc into narrow screens.
    var spacing = style.arcSpacing;
    if (count > 1) {
      spacing = math.min(
        spacing,
        (screenWidth - 16 - style.bubbleSize) / (count - 1),
      );
    }
    final double bubble = math.min(
      style.bubbleSize,
      count > 1 ? spacing - 4 : style.bubbleSize,
    );

    final double middle = (count - 1) / 2;
    final destinations = <Offset>[
      for (var i = 0; i < count; i++)
        Offset(
          (i - middle) * spacing,
          -style.arcHeight +
              (middle == 0
                  ? 0
                  : style.arcDrop * math.pow((i - middle) / middle, 2)),
        ),
    ];

    final timeline = GooTimeline(
      destinations: destinations,
      sourceRadius: style.fabSize / 2,
      bubbleRadius: bubble / 2,
      curve: style.travelCurve,
    );

    final double extra = bubble + style.glowRadius * 2;
    final box = Size(
      math.max(middle * spacing * 2 + extra, style.fabSize * 4) + extra,
      (style.arcHeight + extra) * 2,
    );
    final Offset center = box.center(Offset.zero);

    // The box may be bigger than the screen: it must keep its size so that the
    // liquid and the icons share the same center.
    return OverflowBox(
      alignment: Alignment.topLeft,
      minWidth: box.width,
      maxWidth: box.width,
      minHeight: box.height,
      maxHeight: box.height,
      child: CompositedTransformFollower(
        link: _link,
        showWhenUnlinked: false,
        targetAnchor: Alignment.center,
        followerAnchor: Alignment.center,
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_open, _ripple]),
          builder: (_, __) {
            final double t = _open.value;
            final GooFrame frame = _reducedMotion
                ? GooFrame(
                    circles: <GooCircle>[
                      for (final Offset d in destinations)
                        GooCircle(d, bubble / 2),
                    ],
                    links: const <GooLink>[],
                    reveals: List<double>.filled(count, t),
                  )
                : timeline.frame(t);
            final double turn =
                Curves.easeInOut.transform(((t - 0.12) / 0.5).clamp(0, 1));

            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: GooPainter(
                        frame: frame,
                        style: style,
                        opacity: _reducedMotion ? t : 1,
                      ),
                      foregroundPainter: RipplePainter(
                        progress: _ripple.value,
                        radius: style.fabSize / 2,
                        style: style,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Center(
                        child: _buildIcon(style, turn),
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < count; i++)
                  if (frame.reveals[i] > 0)
                    Positioned(
                      left: center.dx + destinations[i].dx - bubble / 2,
                      top: center.dy + destinations[i].dy - bubble / 2,
                      width: bubble,
                      height: bubble,
                      child: _buildBubble(i, style, frame.reveals[i]),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildBubble(int index, GooeyNavStyle style, double reveal) {
    final GooeyNavAction action = widget.actions[index];
    return IgnorePointer(
      ignoring: !_controller.isOpen || reveal < 0.5,
      child: TapRegion(
        groupId: _tapGroup,
        child: Opacity(
          opacity: reveal,
          child: _Pressable(
            label: action.label,
            pressedScale: style.pressedScale,
            focusColor: style.bubbleIconColor,
            onTap: () => _runAction(action),
            child: Center(
              child: Icon(
                action.icon,
                size: style.bubbleIconSize,
                color: style.bubbleIconColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The idle center button: a glowing gradient disc.
class _ClosedButtonPainter extends CustomPainter {
  const _ClosedButtonPainter(this.style);

  final GooeyNavStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    paintLiquid(
      canvas,
      Path()..addOval(Offset.zero & size),
      style.fabGradient,
      style,
    );
  }

  @override
  bool shouldRepaint(_ClosedButtonPainter oldDelegate) =>
      style != oldDelegate.style;
}

/// A tappable, focusable circle area that shrinks while pressed.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.label,
    required this.onTap,
    required this.pressedScale,
    required this.focusColor,
    required this.child,
    this.selected,
  });

  final String label;
  final VoidCallback onTap;
  final double pressedScale;
  final Color focusColor;
  final Widget child;
  final bool? selected;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _pressed = false;
  bool _focused = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: widget.selected,
      label: widget.label,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _pressed ? widget.pressedScale : 1,
            duration: const Duration(milliseconds: 100),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: _focused
                    ? Border.all(color: widget.focusColor, width: 2)
                    : null,
              ),
              child: ExcludeSemantics(child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}
