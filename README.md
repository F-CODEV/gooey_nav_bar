# gooey_nav_bar

A Flutter bottom navigation bar with a gooey micro-interaction: the center
button splits into liquid bubbles with your actions.

![The center button splitting into three bubbles](https://raw.githubusercontent.com/F-CODEV/gooey_nav_bar/main/doc/demo.gif)

## Features

* Liquid (metaball) animation drawn with `CustomPainter`: no shaders, no
  images and no third-party dependencies.
* 1 to 5 action bubbles, and 0, 2, 4 or 6 destinations.
* Colors, gradients, sizes, shape, gooeyness and timing are configurable.
* Open and close it from code with a controller.
* Closes on outside taps without swallowing them.
* The system back button or gesture closes it before leaving the page.
* Screen reader labels, keyboard activation and reduced-motion support.
* Works with Material, Cupertino or plain widget apps.

## Getting started

```sh
flutter pub add gooey_nav_bar
```

```dart
import 'package:gooey_nav_bar/gooey_nav_bar.dart';
```

## Usage

```dart
Scaffold(
  // Lets your page show behind the notch.
  extendBody: true,
  body: pages[index],
  bottomNavigationBar: GooeyNavBar(
    currentIndex: index,
    onItemTap: (i) => setState(() => index = i),
    items: const [
      GooeyNavItem(icon: Icons.calendar_today_outlined, label: 'Agenda'),
      GooeyNavItem(icon: Icons.people_outline, label: 'People'),
    ],
    actions: [
      GooeyNavAction(
        icon: Icons.videocam_outlined,
        label: 'Video call',
        onPressed: startCall,
      ),
      GooeyNavAction(
        icon: Icons.edit_calendar_outlined,
        label: 'New event',
        onPressed: createEvent,
      ),
      GooeyNavAction(
        icon: Icons.sensors,
        label: 'Go live',
        onPressed: goLive,
      ),
    ],
  ),
)
```

The items are split in halves, one at each side of the button. The `label` of
items and actions is what screen readers announce; it is not drawn.

### Badges on items

`iconBuilder` wraps the icon of an item with any widget, such as
[`gooey_badge`](https://pub.dev/packages/gooey_badge) or Material's `Badge`:

```dart
GooeyNavItem(
  icon: Icons.mail_outline,
  // Screen readers only hear the label, so include the count.
  label: 'Messages, $unread unread',
  iconBuilder: (context, icon) => GooeyBadge(
    count: unread,
    onDismissed: () => setState(() => unread = 0),
    child: icon,
  ),
)
```

### Customize the style

Pass a `style` to one bar, or share it with `GooeyNavBarTheme`. Override only
what you need:

```dart
GooeyNavBarTheme(
  data: const GooeyNavStyle(
    barColor: Color(0xFF17475F),
    fabGradient: LinearGradient(
      colors: [Color(0xFF2EE6C5), Color(0xFF1FA2FF)],
    ),
    fabOpenColor: Color(0xFF10344A),
    fabBorderColor: Color(0xFF2B6A85),
    glowColor: Color(0x802EE6C5),
    inactiveItemColor: Color(0xFF6FA8C0),
    gooeyness: 0.7,
  ),
  child: child,
)
```

| Group | Properties |
| --- | --- |
| Bar | `barColor`, `barGradient`, `barHeight`, `barMargin`, `barRadius`, `barCurvature`, `barShadows` |
| Notch | `notchMargin`, `notchSmoothness`, `notchDepthOffset` |
| Center button | `fabSize`, `fabGradient`, `fabOpenColor`, `fabBorderColor`, `fabBorderWidth`, `fabIconColor`, `fabOpenIconColor`, `fabOpenTurns` |
| Bubbles | `bubbleSize`, `bubbleGradient`, `bubbleIconColor`, `bubbleIconSize`, `glowColor`, `glowRadius` |
| Arc | `arcSpacing`, `arcHeight`, `arcDrop` |
| Liquid | `gooeyness`, `gooeyStretch` |
| Items | `activeItemColor`, `inactiveItemColor`, `itemIconSize`, `pressedScale` |
| Motion | `openDuration`, `closeDuration`, `travelCurve`, `showRipple`, `rippleColor`, `enableHaptics` |

To replace the plus icon, pass any widget as `fabIcon`.

### Control it from code

```dart
final controller = GooeyNavController();

GooeyNavBar(
  controller: controller,
  onOpenChanged: (isOpen) => debugPrint('open: $isOpen'),
  // ...
);

controller.open();
controller.close();
controller.toggle();

// Remember to call controller.dispose().
```

Other options of `GooeyNavBar`: `closeOnActionTap`, `closeOnTapOutside`,
`openSemanticLabel` and `closeSemanticLabel`.

## Example

The [`example`](https://github.com/F-CODEV/gooey_nav_bar/tree/main/example)
app lets you try palettes, the number of actions, the duration and the
gooeyness.

## Inspired by

The interaction is inspired by the Dribbble shot
[Bottom Navigation Micro Interaction](https://dribbble.com/shots/16047718-Bottom-Navigation-Micro-Interaction).
The code is an independent implementation; credit for the motion concept goes
to the author of the shot.

## Issues and contributions

Please use the
[issue tracker](https://github.com/F-CODEV/gooey_nav_bar/issues).
