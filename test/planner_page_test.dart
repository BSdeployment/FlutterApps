import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:time_manager/main.dart';

void main() {
  testWidgets('plans two activities and resolves a real execution deadline', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1180, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var now = DateTime.utc(2026, 12, 14, 10);
    await tester.pumpWidget(MainApp(clock: () => now));

    await tester.enterText(find.byType(TextFormField), 'Morning');
    await tester.tap(find.text('Create block'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Read');
    await tester.enterText(find.byType(TextFormField).at(1), '1');
    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Write');
    await tester.enterText(find.byType(TextFormField).at(1), '5');
    await tester.tap(find.text('Add activity'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start').first);
    await tester.pumpAndSettle();
    expect(find.text('01:00'), findsOneWidget);
    expect(find.text('Write'), findsNWidgets(2));

    now = now.add(const Duration(seconds: 12));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('00:48'), findsOneWidget);
    now = now.add(const Duration(seconds: 48));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Time is up. How did it go?'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Start'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Completed'));
    await tester.pumpAndSettle();
    expect(find.text('Time is up. How did it go?'), findsNothing);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Start'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('narrow layout can switch to dark mode and Hebrew RTL', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(380, 820);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(const MainApp());

    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('עברית'));
    await tester.pumpAndSettle();

    final title = tester.element(find.text('מנהל הזמן'));
    expect(Directionality.of(title), TextDirection.rtl);
    expect(Theme.of(title).brightness, Brightness.dark);
    expect(find.text('יצירת מסגרת'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
