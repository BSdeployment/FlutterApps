import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../execution/execution_engine.dart';

enum Appearance { system, light, dark }

enum WorkspaceDestination { home, execution, history, settings }

final class WorkspacePreferences {
  const WorkspacePreferences({
    this.language = '',
    this.appearance = Appearance.system,
    this.openTo = WorkspaceDestination.home,
  });

  final String language;
  final Appearance appearance;
  final WorkspaceDestination openTo;
}

final class WorkspaceSnapshot {
  const WorkspaceSnapshot({
    this.revision = 0,
    this.plans = const {},
    this.active,
    this.history = const [],
    this.preferences = const WorkspacePreferences(),
  });

  final int revision;
  final Map<String, BlockPlan> plans;
  final ExecutionSession? active;
  final List<ExecutionSession> history;
  final WorkspacePreferences preferences;
}

final class LocalStore extends GeneratedDatabase {
  LocalStore(File file)
    : super(
        NativeDatabase.createInBackground(
          file,
          setup: (database) {
            database.execute('PRAGMA busy_timeout = 3000');
            database.execute('PRAGMA journal_mode = WAL');
            database.execute('PRAGMA synchronous = FULL');
          },
        ),
      );

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) async {
      await customStatement('''
        CREATE TABLE workspace (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          revision INTEGER NOT NULL,
          language TEXT NOT NULL,
          appearance TEXT NOT NULL,
          open_to TEXT NOT NULL
        )
      ''');
      await customStatement(
        "INSERT INTO workspace VALUES (1, 0, '', 'system', 'home')",
      );
      await customStatement(
        'CREATE TABLE plans (id TEXT PRIMARY KEY, payload TEXT NOT NULL)',
      );
      await customStatement('''
        CREATE TABLE sessions (
          id INTEGER PRIMARY KEY,
          is_open INTEGER NOT NULL CHECK (is_open IN (0, 1)),
          payload TEXT NOT NULL
        )
      ''');
      await customStatement(
        'CREATE UNIQUE INDEX one_open_session ON sessions (is_open) WHERE is_open = 1',
      );
    },
    onUpgrade: (_, from, to) async {
      // The first public schema has no predecessor. Never reset unknown versions.
      throw UnsupportedError('Unsupported schema change from $from to $to');
    },
  );

  Future<WorkspaceSnapshot> load() => transaction(() async {
    final settings = await customSelect('SELECT * FROM workspace WHERE id = 1')
        .getSingle();
    final plans = await customSelect('SELECT * FROM plans ORDER BY rowid')
        .get();
    final sessions = await customSelect('SELECT * FROM sessions ORDER BY id')
        .get();
    final active = sessions
        .where((row) => row.read<int>('is_open') == 1)
        .singleOrNull;
    return WorkspaceSnapshot(
      revision: settings.read<int>('revision'),
      plans: {
        for (final row in plans)
          row.read<String>('id'): ExecutionCodec.readPlan(_payload(row)),
      },
      active: active == null
          ? null
          : ExecutionCodec.readSession(_payload(active)),
      history: [
        for (final row in sessions)
          if (row.read<int>('is_open') == 0)
            ExecutionCodec.readSession(_payload(row)),
      ],
      preferences: WorkspacePreferences(
        language: settings.read<String>('language'),
        appearance: Appearance.values.byName(
          settings.read<String>('appearance'),
        ),
        openTo: WorkspaceDestination.values.byName(
          settings.read<String>('open_to'),
        ),
      ),
    );
  });

  Future<void> save(WorkspaceSnapshot before, WorkspaceSnapshot after) =>
      transaction(() async {
        final rows = await customUpdate(
          '''
        UPDATE workspace SET revision = ?, language = ?, appearance = ?, open_to = ?
        WHERE id = 1 AND revision = ?
      ''',
          variables: [
            Variable(after.revision),
            Variable(after.preferences.language),
            Variable(after.preferences.appearance.name),
            Variable(after.preferences.openTo.name),
            Variable(before.revision),
          ],
        );
        if (rows != 1) {
          throw StateError('Workspace changed in another instance');
        }

        for (final id in before.plans.keys) {
          if (!after.plans.containsKey(id)) {
            await customStatement('DELETE FROM plans WHERE id = ?', [id]);
          }
        }
        for (final entry in after.plans.entries) {
          if (identical(before.plans[entry.key], entry.value)) continue;
          await customStatement(
            'INSERT INTO plans (id, payload) VALUES (?, ?) ON CONFLICT (id) DO UPDATE SET payload = excluded.payload',
            [entry.key, jsonEncode(ExecutionCodec.plan(entry.value))],
          );
        }
        final previousHistory = {
          for (final session in before.history) session.id: session,
        };
        final remainingHistory = after.history
            .map((session) => session.id)
            .toSet();
        for (final id in previousHistory.keys) {
          if (!remainingHistory.contains(id)) await _deleteSession(id);
        }
        for (final session in after.history) {
          if (!identical(previousHistory[session.id], session)) {
            await _writeSession(session);
          }
        }
        final previousActive = before.active;
        if (previousActive != null &&
            after.active == null &&
            !remainingHistory.contains(previousActive.id)) {
          await _deleteSession(previousActive.id);
        }
        final active = after.active;
        if (active != null && !identical(before.active, active)) {
          await _writeSession(active);
        }
      });

  Future<void> _deleteSession(int id) =>
      customStatement('DELETE FROM sessions WHERE id = ?', [id]);

  Future<void> _writeSession(ExecutionSession session) => customStatement(
    '''
      INSERT INTO sessions (id, is_open, payload) VALUES (?, ?, ?)
      ON CONFLICT (id) DO UPDATE SET is_open = excluded.is_open, payload = excluded.payload
    ''',
    [
      session.id,
      session.closedAt == null ? 1 : 0,
      jsonEncode(ExecutionCodec.session(session)),
    ],
  );

  static Map<String, Object?> _payload(QueryRow row) =>
      jsonDecode(row.read<String>('payload')) as Map<String, Object?>;
}
