import 'package:flutter_test/flutter_test.dart';
import 'package:time_manager/execution/execution_engine.dart';

const minute = Duration(minutes: 1);

PlannedActivity activity(
  String id, {
  int? minutes,
  StartMode mode = StartMode.manual,
}) => PlannedActivity(
  id: id,
  name: id,
  duration: minutes == null ? null : Duration(minutes: minutes),
  startMode: mode,
);

void main() {
  late DateTime now;
  late ExecutionEngine engine;

  setUp(() {
    now = DateTime.utc(2026, 12, 14, 10);
    engine = ExecutionEngine(clock: () => now);
  });

  void advance(int minutes) {
    now = now.add(Duration(minutes: minutes));
    engine.refresh();
  }

  test('individual pause modes count time differently', () {
    engine.startSession(
      BlockPlan(
        name: 'Work',
        activities: [activity('a', minutes: 3), activity('b', minutes: 3)],
      ),
    );
    engine.startActivity('a');
    engine.startActivity('b');
    advance(1);
    engine.pauseActivity('a', PauseMode.frozen);
    engine.pauseActivity('b', PauseMode.continuing);
    advance(2);
    expect(engine.activeSession!.runs['a']!.remainingAt(now), minute * 2);
    expect(engine.activeSession!.runs['b']!.isPending, isTrue);
    expect(engine.activeSession!.runs['b']!.pauses.single.end, now);
    engine.resumeActivity('a');
    advance(2);
    expect(engine.activeSession!.runs['a']!.isPending, isTrue);
  });

  test(
    'block pause freezes activity clocks and preserves independent pause',
    () {
      engine.startSession(
        BlockPlan(
          name: 'Work',
          budget: minute * 6,
          activities: [activity('a', minutes: 3), activity('b')],
        ),
      );
      engine.startActivity('a');
      engine.startActivity('b');
      engine.pauseActivity('a', PauseMode.continuing);
      advance(1);
      engine.pauseSession(PauseMode.continuing);
      advance(5);
      expect(engine.activeSession!.budgetExpiredAt, now);
      expect(engine.activeSession!.runs['b']!.elapsedAt(now), minute);
      engine.resumeSession();
      expect(engine.activeSession!.runs['a']!.isPaused, isTrue);
      expect(engine.activeSession!.runs['b']!.isRunning, isTrue);
      advance(2);
      expect(engine.activeSession!.runs['a']!.isPending, isTrue);
      expect(engine.activeSession!.runs['b']!.elapsedAt(now), minute * 3);
    },
  );

  test(
    'early outcome holds the next automatic activity until explicitly released',
    () {
      engine.startSession(
        BlockPlan(
          name: 'Work',
          activities: [
            activity('a', minutes: 5, mode: StartMode.automatic),
            activity('b', minutes: 1, mode: StartMode.automatic),
            activity('c', mode: StartMode.automatic),
          ],
        ),
      );
      expect(engine.activeSession!.runs['a']!.isRunning, isTrue);
      advance(1);
      engine.finishActivity('a', ActivityResult.completed, notes: ' finished ');
      expect(engine.activeSession!.runs['a']!.notes, 'finished');
      expect(engine.activeSession!.runs['a']!.elapsedAt(now), minute);
      expect(engine.activeSession!.runs['b'], isNull);
      engine.advanceAutomatic();
      advance(10);
      expect(engine.advanceAutomatic(), isFalse);
      expect(engine.activeSession!.runs['c'], isNull);
      expect(engine.extendActivity('b', minute * 2), isTrue);
      expect(engine.activeSession!.runs['b']!.remainingAt(now), minute * 2);
      advance(2);
      expect(engine.resolveActivity('b', ActivityResult.notDone), isTrue);
      expect(engine.activeSession!.runs['c']!.isRunning, isTrue);
    },
  );

  test('future edits survive recovery without changing the original', () {
    final first = activity('a');
    final deleted = activity('b');
    final last = activity('c');
    engine.startSession(
      BlockPlan(id: 'plan', name: 'Work', activities: [first, deleted, last]),
    );
    engine.startActivity('a');
    expect(
      engine.updateFutureActivities([last, activity('d', minutes: 8)]),
      isTrue,
    );
    expect(engine.updateFutureActivities([first]), isFalse);
    final session = engine.activeSession!;
    final copy = ExecutionCodec.readSession(ExecutionCodec.session(session));
    final restored = ExecutionEngine.restore(clock: () => now, session: copy);
    expect(
      restored.activeSession!.originalPlan.activities.map((item) => item.id),
      ['a', 'b', 'c'],
    );
    expect(restored.activeSession!.futureActivities.map((item) => item.id), [
      'c',
      'd',
    ]);
    expect(
      restored.closeSession(unfinishedResult: ActivityResult.deferred),
      isFalse,
    );
    restored.finishActivity('a', ActivityResult.notDone);
    expect(restored.closeSession(), isFalse);
    expect(
      restored.closeSession(unfinishedResult: ActivityResult.deferred),
      isTrue,
    );
    expect(restored.closedSessions.single.runs['c']!.startedAt, isNull);
    expect(
      restored.closedSessions.single.runs['c']!.result,
      ActivityResult.deferred,
    );
  });

  test('frozen block recovery does not use wall time until resumed', () {
    engine.startSession(
      BlockPlan(name: 'Work', budget: minute * 3, activities: [activity('a')]),
    );
    engine.startActivity('a');
    advance(1);
    engine.pauseSession(PauseMode.frozen);
    advance(42);
    final restored = ExecutionEngine.restore(
      clock: () => now,
      session: engine.activeSession!,
    );
    expect(restored.activeSession!.elapsedAt(now), minute);
    expect(restored.activeSession!.runs['a']!.elapsedAt(now), minute);
    restored.resumeSession();
    now = now.add(minute * 2);
    restored.refresh();
    expect(restored.activeSession!.budgetExpiredAt, now);
    expect(restored.activeSession!.runs['a']!.isRunning, isTrue);
  });
}
