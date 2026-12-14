import 'package:flutter_test/flutter_test.dart';
import 'package:time_manager/execution/execution_engine.dart';

void main() {
  late DateTime now;
  late ExecutionEngine engine;
  late List<PlannedActivity> activities;
  late BlockPlan plan;

  setUp(() {
    now = DateTime.utc(2026, 12, 14, 10);
    engine = ExecutionEngine(clock: () => now);
    activities = [
      PlannedActivity(
        id: 'a',
        name: 'First',
        duration: const Duration(minutes: 20),
      ),
      PlannedActivity(
        id: 'b',
        name: 'Second',
        duration: const Duration(minutes: 40),
      ),
      PlannedActivity(
        id: 'c',
        name: 'Third',
        duration: const Duration(minutes: 10),
      ),
    ];
    plan = BlockPlan(name: 'Morning', activities: activities);
  });

  test(
    'one open session, with independent records and an immutable plan',
    () async {
      final starts = await Future.wait([
        Future(() => engine.startSession(plan)),
        Future(() => engine.startSession(plan)),
      ]);
      expect(starts.where((accepted) => accepted), hasLength(1));
      engine.startActivity('a');
      expect(engine.startActivity('a'), isFalse);
      expect(engine.closeSession(), isFalse);
      now = now.add(const Duration(minutes: 21));
      expect(engine.startSession(plan), isFalse);
      expect(engine.closeSession(), isFalse);
      engine.resolveActivity('a', ActivityResult.completed);
      expect(engine.resolveActivity('a', ActivityResult.notDone), isFalse);
      expect(
        engine.closeSession(unfinishedResult: ActivityResult.notDone),
        isTrue,
      );
      final previous = engine.closedSessions.single;
      activities.clear();
      expect(previous.originalPlan.activities, hasLength(3));
      expect(
        () => previous.originalPlan.activities.clear(),
        throwsUnsupportedError,
      );
      expect(() => previous.runs.clear(), throwsUnsupportedError);

      expect(engine.startSession(plan), isTrue);
      expect(engine.activeSession!.id, isNot(previous.id));
      expect(engine.activeSession!.runs, isEmpty);
      expect(engine.startActivity('a'), isTrue);
      expect(previous.runs['a']!.result, ActivityResult.completed);
      expect(engine.closedSessions.single, same(previous));
    },
  );

  test(
    'expiry blocks new starts while an already running activity continues',
    () {
      engine.startSession(plan);
      expect(engine.startActivity('a'), isTrue);
      expect(engine.startActivity('b'), isTrue);
      now = now.add(const Duration(minutes: 20));

      // The start command must notice expiry even before the UI refreshes.
      expect(engine.startActivity('c'), isFalse);
      final session = engine.activeSession!;
      expect(session.runs['a']!.isPending, isTrue);
      expect(session.runs['a']!.result, isNull);
      expect(session.runs['b']!.isRunning, isTrue);
      expect(session.runs['b']!.remainingAt(now), const Duration(minutes: 20));
      expect(session.nextActivity!.id, 'c');

      expect(engine.resolveActivity('a', ActivityResult.notDone), isTrue);
      expect(engine.activeSession!.runs.containsKey('c'), isFalse);
      expect(engine.startActivity('c'), isTrue);
    },
  );

  test('simultaneous expirations each need a decision', () {
    engine.startSession(plan);
    engine.startActivity('b');
    now = now.add(const Duration(minutes: 20));
    engine.startActivity('a');
    now = now.add(const Duration(minutes: 20));
    engine.refresh();
    final expired = engine.activeSession!;
    expect(expired.runs.values.where((run) => run.isPending), hasLength(2));
    expect(expired.runs.values.map((run) => run.expiredAt).toSet(), {now});
    engine.refresh();
    expect(engine.activeSession, same(expired));

    engine.resolveActivity('b', ActivityResult.completed);
    expect(engine.startActivity('c'), isFalse);
    engine.resolveActivity('a', ActivityResult.notDone);
    expect(engine.startActivity('c'), isTrue);
  });

  test(
    'restoring a stored state produces one pending decision at the deadline',
    () {
      engine.startSession(plan);
      engine.startActivity('a');
      now = DateTime.utc(2026, 12, 14, 10, 5);
      final saved = engine.activeSession!;
      now = DateTime.utc(2026, 12, 14, 10, 35);

      final restored = ExecutionEngine.restore(
        clock: () => now,
        session: saved,
      );
      final recovered = restored.activeSession!;
      expect(recovered.runs, hasLength(1));
      expect(
        recovered.runs['a']!.expiredAt,
        DateTime.utc(2026, 12, 14, 10, 20),
      );
      expect(recovered.runs['a']!.isPending, isTrue);
      expect(recovered.runs['a']!.result, isNull);
      expect(restored.startActivity('b'), isFalse);
      expect(restored.activeSession, same(recovered));

      final repeated = ExecutionEngine.restore(
        clock: () => now,
        session: recovered,
      );
      expect(repeated.activeSession, same(recovered));
      expect(saved.runs['a']!.isRunning, isTrue);
    },
  );

  test(
    'supports empty plans and rejects invalid durations and duplicate IDs',
    () {
      expect(
        engine.startSession(BlockPlan(name: 'Empty', activities: [])),
        isTrue,
      );
      expect(engine.activeSession!.nextActivity, isNull);
      expect(engine.startActivity('missing'), isFalse);
      expect(engine.closeSession(), isTrue);
      expect(
        () => PlannedActivity(id: 'bad', name: 'Bad', duration: Duration.zero),
        throwsArgumentError,
      );
      expect(
        () => BlockPlan(
          name: 'Invalid',
          activities: [activities.first, activities.first],
        ),
        throwsArgumentError,
      );
    },
  );
}
