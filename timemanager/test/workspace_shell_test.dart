<<<<<<< HEAD
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:time_manager/execution/execution_engine.dart';
import 'package:time_manager/l10n/app_localizations.dart';
import 'package:time_manager/main.dart';
import 'package:time_manager/ui/workspace_shell.dart';
import 'package:time_manager/workspace/local_store.dart';
import 'package:time_manager/workspace/workspace.dart';
=======
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:time_manager/main.dart';
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e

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

<<<<<<< HEAD
  testWidgets(
    'settings opens localized About and launches the project externally',
    (tester) async {
      viewport(tester, const Size(390, 650));
      PackageInfo.setMockInitialValues(
        appName: 'Time Manager',
        packageName: 'test.time_manager',
        version: '2.3.4',
        buildNumber: '5',
        buildSignature: '',
      );
      const channel = MethodChannel('plugins.flutter.io/url_launcher');
      final messenger = tester.binding.defaultBinaryMessenger;
      final launches = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        launches.add(call);
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      final workspace = Workspace();
      addTearDown(workspace.dispose);
      await workspace.load();
      await workspace.savePreferences(
        const WorkspacePreferences(openTo: WorkspaceDestination.settings),
      );

      for (final (language, title, version, direction) in [
        ('en', 'About the app', 'Version 2.3.4', TextDirection.ltr),
        ('he', 'אודות האפליקציה', 'גרסה 2.3.4', TextDirection.rtl),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            locale: Locale(language),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: WorkspaceShell(workspace: workspace),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(NavigationDestination), findsNWidgets(4));
        await tap(tester, title);
        expect(find.text('Time Manager'), findsOneWidget);
        expect(find.text(version), findsOneWidget);
        expect(
          Directionality.of(tester.element(find.text(version))),
          direction,
        );
        expect(find.byType(NavigationBar), findsNothing);
        expect(launches, isEmpty);
        await tap(
          tester,
          language == 'he'
              ? 'צפייה בפרויקט ב־GitHub'
              : 'View project on GitHub',
        );
        final launch = launches.removeLast();
        expect(launch.method, 'launch');
        expect(
          launch.arguments['url'],
          'https://github.com/BSdeployment/FlutterApps/tree/main/timemanager',
        );
        expect(launch.arguments['useWebView'], isFalse);
        if (language == 'he') {
          messenger.setMockMethodCallHandler(channel, null);
          await tap(tester, 'צפייה בפרויקט ב־GitHub');
          expect(find.text('לא ניתן לפתוח את GitHub בדפדפן.'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.widgetWithText(ListTile, title), findsOneWidget);
      }
    },
  );

  testWidgets('opening a notification reveals the activity queue', (
    tester,
  ) async {
    viewport(tester, const Size(390, 650));
    final workspace = Workspace(clock: () => DateTime.utc(2026, 12, 15));
    addTearDown(workspace.dispose);
    await workspace.load();
    await workspace.savePreferences(
      const WorkspacePreferences(openTo: WorkspaceDestination.settings),
    );
    final plan = BlockPlan(
      name: 'Today',
      activities: [
        PlannedActivity(
          id: 'running',
          name: 'Current task',
          startMode: StartMode.automatic,
        ),
        PlannedActivity(id: 'next', name: 'Next task'),
      ],
    );
    await workspace.execute((engine) => engine.startSession(plan));
    final notificationOpens = ValueNotifier(0);
    addTearDown(notificationOpens.dispose);

    Widget app() => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ValueListenableBuilder<int>(
        valueListenable: notificationOpens,
        builder: (_, count, _) =>
            WorkspaceShell(workspace: workspace, notificationOpenCount: count),
      ),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    final queue = find.text('Activity queue');
    expect(queue, findsNothing);

    notificationOpens.value++;
    await tester.pumpAndSettle();
    expect(queue.hitTestable(), findsOneWidget);
    expect(find.text('Next task').hitTestable(), findsWidgets);

    await tap(tester, 'Focus');
    expect(queue, findsNothing);
    notificationOpens.value++;
    await tester.pumpAndSettle();
    expect(queue.hitTestable(), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(queue.hitTestable(), findsOneWidget);
  });

=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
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
<<<<<<< HEAD
    'a countdown exposes only a checkbox for the system notification',
    (tester) async {
      viewport(tester, const Size(390, 840));
      await tester.pumpWidget(const MainApp());
      await tester.pumpAndSettle();
      await tap(tester, 'Quick timer');
      final alert = find.widgetWithText(
        CheckboxListTile,
        'Notify when the timer ends',
      );
      expect(tester.widget<CheckboxListTile>(alert).value, isFalse);
      await tap(tester, 'Notify when the timer ends');
      expect(tester.widget<CheckboxListTile>(alert).value, isTrue);
      expect(find.byType(ChoiceChip), findsNothing);
      await tap(tester, 'Countdown');
      await tap(tester, 'Stopwatch');
      expect(alert, findsNothing);
    },
  );

  testWidgets(
    'delete controls cancel, remove saved activities and erase history',
    (tester) async {
      viewport(tester, const Size(1200, 900));
      var now = DateTime.utc(2026, 12, 14, 10);
      await tester.pumpWidget(MainApp(clock: () => now));
      await tester.pumpAndSettle();

      Future<void> openDelete(String name) async {
        final button = find.byTooltip('Delete $name');
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await tap(tester, 'New time block');
      await tester.enterText(find.byType(TextFormField).first, 'Morning');
      await addTimedActivity(tester, 'Read', '1');
      await addTimedActivity(tester, 'Write', '5');
      await addTimedActivity(tester, 'Walk', '5');
      await tap(tester, 'Save');
      await tap(tester, '3 activities');
      await openDelete('Write');
      await tap(tester, 'Cancel');
      expect(find.text('Write'), findsOneWidget);
      await openDelete('Write');
      await tap(tester, 'Delete permanently');
      expect(find.text('Write'), findsNothing);

      await tap(tester, 'Start block');
      await tap(tester, 'Start now');
      await tap(tester, 'Focus');
      await openDelete('Read');
      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tap(tester, 'Delete permanently');
      expect(find.text('Decision required'), findsNothing);
      await tap(tester, 'Exit focus');
      await tap(tester, 'Start now');
      await tap(tester, 'Complete');
      await tap(tester, 'Save');
      await tap(tester, 'Close block');
      await tap(tester, 'History');
      await tap(tester, 'Morning');
      await openDelete('Walk');
      await tap(tester, 'Delete permanently');
      expect(find.text('Walk'), findsNothing);
      await tap(tester, 'Run again');
      expect(find.text('No activities left to start'), findsOneWidget);

      await openDelete('Morning');
      await tap(tester, 'Delete permanently');
      expect(find.text('No block is running'), findsOneWidget);
      await tap(tester, 'History');
      await openDelete('Morning');
      await tap(tester, 'Delete permanently');
      expect(
        find.text('Completed executions will appear here.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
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
<<<<<<< HEAD
      expect(
        tester.widget<Title>(find.byType(Title).first).title,
        'Time Manager',
      );
=======
>>>>>>> 1eb42be83c19a605dd8330e9031a920a73739e1e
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
