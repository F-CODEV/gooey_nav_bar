import 'package:flutter_test/flutter_test.dart';
import 'package:gooey_nav_bar_example/main.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Only the buttons of the bar: the SnackBar repeats the action names.
  Finder button(String label) => find.byWidgetPredicate(
    (w) =>
        w is Semantics &&
        (w.properties.button ?? false) &&
        w.properties.label == label,
  );

  // Waits for the animation and leaves it on screen for a moment.
  Future<void> settle(WidgetTester tester) async {
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('the demo works end to end', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await settle(tester);

    // Items change the page.
    await tap(tester, button('People'));
    expect(find.text('People'), findsOneWidget);
    await tap(tester, button('Agenda'));
    expect(find.text('Agenda'), findsOneWidget);

    // Every bubble can be tapped and closes the menu.
    for (final label in <String>['Video call', 'New event', 'Go live']) {
      await tap(tester, button('Open actions'));
      await tap(tester, button(label));
      expect(find.widgetWithText(SnackBar, label), findsOneWidget);
      expect(button(label), findsNothing);
    }

    // The center button closes it too.
    await tap(tester, button('Open actions'));
    await tap(tester, button('Close actions'));
    expect(button('Go live'), findsNothing);

    // So does a tap outside, which still reaches the page.
    await tap(tester, button('Open actions'));
    await tap(tester, find.text('Ocean'));
    expect(button('Go live'), findsNothing);
    expect(
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Ocean')),
      isA<ChoiceChip>().having((c) => c.selected, 'selected', isTrue),
    );
    await tap(tester, button('Open actions'));
    await tap(tester, button('Close actions'));

    // Five actions fit on the screen.
    await tap(tester, find.text('Sunset'));
    await tester.drag(find.byType(Slider).first, const Offset(400, 0));
    await settle(tester);
    expect(find.text('Actions: 5'), findsOneWidget);
    await tap(tester, button('Open actions'));
    final Size screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    for (final label in <String>[
      'Video call',
      'New event',
      'Go live',
      'Photo',
      'Audio',
    ]) {
      final Offset center = tester.getCenter(button(label));
      expect(center.dx, inInclusiveRange(20, screen.width - 20));
    }
    await tap(tester, button('Audio'));
    expect(find.widgetWithText(SnackBar, 'Audio'), findsOneWidget);
  });
}
