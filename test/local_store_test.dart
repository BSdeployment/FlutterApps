import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:time_manager/execution/execution_engine.dart';
import 'package:time_manager/workspace/local_store.dart';
import 'package:time_manager/workspace/workspace.dart';

void main() {
  test('SQLite reopens a pending decision once and preserves plans, history and settings', () async {
    final folder = await Directory.systemTemp.createTemp('time-manager-test-');
    addTearDown(() => folder.delete(recursive: true));
    final file = File(
      '${folder.path}${Platform.pathSeparator}workspace.sqlite',
    );
    var now = DateTime.utc(2026, 12, 14, 10);
    final plan = BlockPlan(
      id: 'morning',
      name: 'Morning',
      activities: [
        PlannedActivity(
          id: 'a',
          name: 'Read',
          duration: const Duration(minutes: 1),
        ),
      ],
    );
    var store = LocalStore(file);
    var workspace = Workspace(clock: () => now, store: store);
    await workspace.load();
    expect(await workspace.savePlan(plan), isTrue);
    expect(
      await workspace.savePreferences(
        const WorkspacePreferences(language: 'he', appearance: Appearance.dark),
      ),
      isTrue,
    );
    expect(
      await workspace.execute((engine) => engine.startSession(plan)),
      isTrue,
    );
    expect(
      await workspace.execute((engine) => engine.startActivity('a')),
      isTrue,
    );
    expect(
      await workspace.execute(
        (engine) => engine.pauseActivity('a', PauseMode.continuing),
      ),
      isTrue,
    );
    workspace.dispose();
    await store.close();

    now = now.add(const Duration(minutes: 2));
    store = LocalStore(file);
    workspace = Workspace(clock: () => now, store: store);
    await workspace.load();
    expect(
      workspace.snapshot.active!.runs['a']!.expiredAt,
      DateTime.utc(2026, 12, 14, 10, 1),
    );
    expect(workspace.snapshot.active!.runs['a']!.result, isNull);
    expect(
      workspace.snapshot.active!.runs['a']!.pauses.single.mode,
      PauseMode.continuing,
    );
    expect(
      workspace.snapshot.active!.runs['a']!.pauses.single.end,
      DateTime.utc(2026, 12, 14, 10, 1),
    );
    expect(workspace.snapshot.preferences.appearance, Appearance.dark);
    expect(workspace.snapshot.preferences.language, 'he');
    final revision = workspace.snapshot.revision;
    await workspace.load();
    expect(workspace.snapshot.revision, revision);
    expect(
      workspace.snapshot.active!.runs.values.where((run) => run.isPending),
      hasLength(1),
    );
    await workspace.execute(
      (engine) => engine.resolveActivity(
        'a',
        ActivityResult.completed,
        notes: 'A note',
      ),
    );
    expect(await workspace.execute((engine) => engine.closeSession()), isTrue);
    expect(
      await workspace.execute(
        (engine) => engine.startSession(workspace.snapshot.plans['morning']!),
      ),
      isTrue,
    );
    final stored = await store.load();
    expect(stored.history.single.id, isNot(stored.active!.id));
    expect(stored.history.single.runs['a']!.notes, 'A note');
    expect(stored.active!.runs, isEmpty);
    workspace.dispose();
    await store.close();
  });

  test(
    'stale writers cannot replace newer state, and failed writes roll back',
    () async {
      final folder = await Directory.systemTemp.createTemp(
        'time-manager-race-',
      );
      addTearDown(() => folder.delete(recursive: true));
      final file = File(
        '${folder.path}${Platform.pathSeparator}workspace.sqlite',
      );
      final first = LocalStore(file);
      final wasSuppressed = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      addTearDown(
        () =>
            driftRuntimeOptions.dontWarnAboutMultipleDatabases = wasSuppressed,
      );
      final second = LocalStore(file);
      addTearDown(first.close);
      addTearDown(second.close);
      final before = await first.load();
      final stale = await second.load();
      final engine = ExecutionEngine(clock: () => DateTime.utc(2026));
      engine.startSession(BlockPlan(id: 'one', name: 'One', activities: []));
      await first.save(
        before,
        WorkspaceSnapshot(revision: 1, active: engine.activeSession),
      );
      await expectLater(
        second.save(stale, const WorkspaceSnapshot(revision: 1)),
        throwsStateError,
      );
      final winner = await second.load();
      expect(winner.active!.originalPlan.id, 'one');
      expect(winner.revision, 1);

      // A different open session violates the SQL invariant even with a fresh revision.
      engine.closeSession();
      final third = ExecutionEngine.fromSessions(
        clock: () => DateTime.utc(2026),
        closed: engine.closedSessions,
      );
      third.startSession(BlockPlan(id: 'two', name: 'Two', activities: []));
      await expectLater(
        second.save(
          winner,
          WorkspaceSnapshot(revision: 2, active: third.activeSession),
        ),
        throwsException,
      );
      expect((await second.load()).revision, 1);
      expect((await second.load()).active!.originalPlan.id, 'one');
    },
  );

  test('refuses a newer database schema without replacing it', () async {
    final folder = await Directory.systemTemp.createTemp(
      'time-manager-schema-',
    );
    addTearDown(() => folder.delete(recursive: true));
    final file = File(
      '${folder.path}${Platform.pathSeparator}workspace.sqlite',
    );
    final original = LocalStore(file);
    await original.load();
    await original.customStatement('PRAGMA user_version = 2');
    await original.close();

    for (var attempt = 0; attempt < 2; attempt++) {
      final reopened = LocalStore(file);
      try {
        await expectLater(
          reopened.load(),
          throwsA(
            predicate<Object>(
              (error) => error.toString().contains(
                'Unsupported schema change from 2 to 1',
              ),
            ),
          ),
        );
      } finally {
        await reopened.close();
      }
    }
  });
}
