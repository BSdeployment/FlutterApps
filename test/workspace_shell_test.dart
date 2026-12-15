import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:time_manager/main.dart';

void main() {
  Future<void> tap(WidgetTester tester, String text) async {
    final target = find.text(text);
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  void viewport(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> addTimedActivity(
    WidgetTester tester,
    String name,
    String minutes,
  ) async {
    await tap(tester, 'Add activity');
    final form = find.descendant(
      of: find.byType(AlertDialog).last,
      matching: find.byType(TextFormField),
    );
    await tester.enterText(form.at(0), name);
    await tester.enterText(form.at(1), minutes);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog).last,
        matching: find.text('Save'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'desktop plans a block and resolves expiration through the execution screen',
    (tester) async {
      viewport(tester, const Size(1400, 960));
      var now = DateTime.utc(2026, 12, 14, 10);
      await tester.pumpWidget(MainApp(clock: () => now));
      await tester.pumpAndSettle();
      expect(
        Theme.of(tester.element(find.text('Time Manager'))).brightness,
        Brightness.light,
      );

      await tap(tester, 'New time block');
      await tester.enterText(find.byType(TextFormField).first, 'Morning');
      await addTimedActivity(tester, 'Read', '1');
      await addTimedActivity(tester, 'Write', '5');
      await tap(tester, 'Save');
      await tap(tester, 'Start block');
      await tap(tester, 'Start now');
      expect(find.text('01:00'), findsOneWidget);

      now = now.add(const Duration(seconds: 12));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(find.text('00:48'), findsOneWidget);

      now = now.add(const Duration(seconds: 48));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.text('Time is up. How did it go?'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Start'))
            .onPressed,
        isNull,
      );
      await tap(tester, 'Outcome');
      await tester.enterText(find.byType(TextField), 'Chapter one');
      await tap(tester, 'Save');
      expect(find.text('Time is up. How did it go?'), findsNothing);
      expect(
        tester
            .widget<TextButton>(find.widgetWithText(TextButton, 'Start'))
            .onPressed,
        isNotNull,
      );

      await tap(tester, 'Close block');
      await tap(tester, 'Mark as not done');
      await tap(tester, 'History');
      await tap(tester, 'Morning');
      expect(find.textContaining('Chapter one'), findsOneWidget);
      expect(find.text('Run again'), findsOneWidget);
    },
  );

  testWidgets(
    'narrow shell switches to Hebrew RTL and persists appearance in the workspace',
    (tester) async {
      viewport(tester, const Size(390, 840));
      await tester.pumpWidget(const MainApp());
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pumpAndSettle();
      final settings = find.byWidgetPredicate(
        (widget) => widget is DropdownButtonFormField,
      );
      await tester.tap(settings.at(0));
      await tester.pumpAndSettle();
      await tap(tester, 'Dark');
      await tester.tap(settings.at(1));
      await tester.pumpAndSettle();
      await tap(tester, 'עברית');

      final text = tester.element(
        find.text('בחירת השפה וכיוון הקריאה של האפליקציה.'),
      );
      expect(Directionality.of(text), TextDirection.rtl);
      expect(Theme.of(text).brightness, Brightness.dark);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a quick stopwatch supports focus and freezing time', (
    tester,
  ) async {
    viewport(tester, const Size(1200, 900));
    var now = DateTime.utc(2026, 12, 14, 10);
    await tester.pumpWidget(MainApp(clock: () => now));
    await tester.pumpAndSettle();
    await tap(tester, 'Quick timer');
    await tester.enterText(find.byType(TextFormField).first, 'Stretch');
    await tap(tester, 'Countdown');
    await tap(tester, 'Stopwatch');
    await tap(tester, 'Start');
    await tap(tester, 'Focus');
    expect(find.text('Exit focus'), findsOneWidget);
    expect(find.text('Activity queue'), findsNothing);
    now = now.add(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('Time elapsed'), findsOneWidget);
    await tap(tester, 'Pause');
    await tap(tester, 'Freeze the clock');
    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('01:20'), findsNothing);
    expect(find.text('00:20'), findsOneWidget);
  });
}
