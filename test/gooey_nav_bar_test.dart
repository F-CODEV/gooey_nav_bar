import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_nav_bar/gooey_nav_bar.dart';

const IconData _icon = IconData(0xe800);

void main() {
  late List<String> log;
  setUp(() => log = <String>[]);

  Widget app({
    GooeyNavController? controller,
    GooeyNavStyle? style,
    bool closeOnActionTap = true,
    bool disableAnimations = false,
    Widget Function(BuildContext, Widget)? iconBuilder,
  }) {
    return WidgetsApp(
      color: const Color(0xFF000000),
      builder: (context, _) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: disableAnimations),
        child: Overlay(
          initialEntries: <OverlayEntry>[
            OverlayEntry(
              builder: (_) => Column(
                children: <Widget>[
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => log.add('background'),
                    ),
                  ),
                  GooeyNavBar(
                    controller: controller,
                    style: style,
                    closeOnActionTap: closeOnActionTap,
                    currentIndex: 0,
                    onItemTap: (i) => log.add('item $i'),
                    onOpenChanged: (open) => log.add('open $open'),
                    items: <GooeyNavItem>[
                      const GooeyNavItem(icon: _icon, label: 'Agenda'),
                      GooeyNavItem(
                        icon: _icon,
                        label: 'People',
                        iconBuilder: iconBuilder,
                      ),
                    ],
                    actions: <GooeyNavAction>[
                      for (final name in <String>['Video', 'Event', 'Live'])
                        GooeyNavAction(
                          icon: _icon,
                          label: name,
                          onPressed: () => log.add(name),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Finder button(String label) => find.bySemanticsLabel(label);

  testWidgets('reports item taps', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(button('People'));
    expect(log, <String>['item 1']);
  });

  testWidgets('iconBuilder wraps the icon of its item', (tester) async {
    const Key extra = Key('extra');
    Widget? received;
    await tester.pumpWidget(
      app(
        iconBuilder: (_, Widget icon) => Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            received = icon,
            const Positioned(
              right: 0,
              top: 0,
              child: SizedBox.square(key: extra, dimension: 8),
            ),
          ],
        ),
      ),
    );
    expect(find.byKey(extra), findsOneWidget);
    expect(find.byWidget(received!), findsOneWidget);

    // Taps on what was added still select the item.
    await tester.tapAt(tester.getCenter(find.byKey(extra)));
    expect(log, <String>['item 1']);
  });

  testWidgets('the button opens and closes the bubbles', (tester) async {
    await tester.pumpWidget(app());
    expect(button('Video'), findsNothing);

    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();
    expect(button('Video'), findsOneWidget);
    expect(button('Live'), findsOneWidget);

    await tester.tap(button('Close actions'));
    await tester.pumpAndSettle();
    expect(button('Video'), findsNothing);
    expect(log, <String>['open true', 'open false']);
  });

  testWidgets('a bubble outside the bar runs its action', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();

    await tester.tap(button('Live'));
    await tester.pumpAndSettle();
    expect(log, <String>['open true', 'open false', 'Live']);
    expect(button('Live'), findsNothing);
  });

  testWidgets('can stay open after an action', (tester) async {
    await tester.pumpWidget(app(closeOnActionTap: false));
    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();

    await tester.tap(button('Video'));
    await tester.pumpAndSettle();
    expect(button('Video'), findsOneWidget);
  });

  testWidgets('an outside tap closes and reaches the app', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(log, <String>['open true', 'open false', 'background']);
  });

  testWidgets('empty space around the bubbles is not blocked', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();

    // Between two bubbles, inside the overlay area.
    final Offset video = tester.getCenter(button('Video'));
    final Offset event = tester.getCenter(button('Event'));
    await tester.tapAt(Offset((video.dx + event.dx) / 2, event.dy - 40));
    expect(log, contains('background'));
  });

  testWidgets('keeps bubbles aligned on a very small screen', (tester) async {
    tester.view.physicalSize = const Size(320, 220);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    final Offset center = tester.getCenter(button('Open actions'));
    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();

    final Offset middle = tester.getCenter(button('Event'));
    expect(middle.dx, closeTo(center.dx, 0.1));
    expect(middle.dy, closeTo(center.dy - 82, 0.1));
  });

  testWidgets('follows its controller', (tester) async {
    final controller = GooeyNavController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(controller: controller));

    controller.open();
    await tester.pumpAndSettle();
    expect(button('Event'), findsOneWidget);

    controller.close();
    await tester.pumpAndSettle();
    expect(button('Event'), findsNothing);
  });

  testWidgets('going back closes the bubbles first', (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
            PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, __) => builder(context),
        ),
        home: const Text('home'),
      ),
    );
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.push(
      PageRouteBuilder<void>(
        pageBuilder: (_, __, ___) => Align(
          alignment: Alignment.bottomCenter,
          child: GooeyNavBar(
            currentIndex: 0,
            onItemTap: (_) {},
            items: const <GooeyNavItem>[],
            actions: <GooeyNavAction>[
              GooeyNavAction(icon: _icon, label: 'Event', onPressed: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(button('Event'), findsNothing);
    expect(find.byType(GooeyNavBar), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(GooeyNavBar), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('can start open', (tester) async {
    final controller = GooeyNavController(isOpen: true);
    addTearDown(controller.dispose);
    await tester.pumpWidget(app(controller: controller));
    await tester.pumpAndSettle();
    expect(button('Event'), findsOneWidget);
  });

  testWidgets('animates every frame without errors', (tester) async {
    await tester.pumpWidget(app());
    for (final label in <String>['Open actions', 'Close actions']) {
      await tester.tap(button(label));
      for (var i = 0; i < 70; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('fades quickly with reduced motion', (tester) async {
    await tester.pumpWidget(app(disableAnimations: true));
    await tester.tap(button('Open actions'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
    expect(button('Event'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('takes its style from GooeyNavBarTheme', (tester) async {
    const style = GooeyNavStyle(barHeight: 90);
    await tester.pumpWidget(
      GooeyNavBarTheme(data: style, child: app()),
    );
    final Size themed = tester.getSize(find.byType(GooeyNavBar));
    await tester.pumpWidget(app(style: const GooeyNavStyle()));
    final Size plain = tester.getSize(find.byType(GooeyNavBar));
    expect(themed.height - plain.height, 90 - 68);
  });

  testWidgets('the icon takes fabOpenIconColor when open', (tester) async {
    const red = Color(0xFFFF0000);
    await tester.pumpWidget(
      app(style: const GooeyNavStyle(fabOpenIconColor: red)),
    );
    await tester.tap(button('Open actions'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter.runtimeType}' == 'PlusPainter',
      ),
      paints..line(color: red),
    );
  });

  test('styles compare by value and interpolate', () {
    const a = GooeyNavStyle();
    final b = a.copyWith(barHeight: 100);
    expect(a.copyWith(), a);
    expect(a.copyWith().hashCode, a.hashCode);
    expect(b, isNot(a));
    expect(GooeyNavStyle.lerp(a, b, 0.5).barHeight, 84);
  });
}
