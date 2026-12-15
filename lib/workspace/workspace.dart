import 'package:flutter/foundation.dart';

import '../execution/execution_engine.dart';
import 'local_store.dart';

/// Serializes commands and publishes state only after the local commit succeeds.
final class Workspace extends ChangeNotifier {
  Workspace({required this.clock, this._store});

  final ExecutionClock clock;
  final LocalStore? _store;
  WorkspaceSnapshot _snapshot = const WorkspaceSnapshot();
  Future<void> _tail = Future.value();
  bool _failed = false;
  bool _disposed = false;

  WorkspaceSnapshot get snapshot => _snapshot;
  bool get failed => _failed;

  Future<void> get settled => _tail;

  Future<void> reconcile() async {
    if (_snapshot.active?.hasDeadlineAt(clock()) ?? false) {
      await execute((_) => true);
    }
  }

  Future<void> load() async {
    await _tail;
    final store = _store;
    if (store != null) _snapshot = await store.load();
    _failed = false;
    if (!await execute((_) => true)) {
      throw StateError('Workspace recovery failed');
    }
    if (!_disposed) notifyListeners();
  }

  Future<bool> execute(bool Function(ExecutionEngine engine) command) {
    var accepted = false;
    return _enqueue((before) {
      final engine = ExecutionEngine.fromSessions(
        clock: clock,
        active: before.active,
        closed: before.history,
      );
      accepted = command(engine);
      final history = engine.closedSessions;
      if (identical(engine.activeSession, before.active) &&
          history.length == before.history.length) {
        return null;
      }
      return WorkspaceSnapshot(
        revision: before.revision + 1,
        plans: before.plans,
        active: engine.activeSession,
        history: history,
        preferences: before.preferences,
      );
    }).then((saved) => saved && accepted);
  }

  Future<bool> savePlan(BlockPlan plan) => _enqueue(
    (before) => WorkspaceSnapshot(
      revision: before.revision + 1,
      plans: Map.unmodifiable({...before.plans, plan.id: plan}),
      active: before.active,
      history: before.history,
      preferences: before.preferences,
    ),
  );

  Future<bool> savePreferences(WorkspacePreferences preferences) => _enqueue(
    (before) => WorkspaceSnapshot(
      revision: before.revision + 1,
      plans: before.plans,
      active: before.active,
      history: before.history,
      preferences: preferences,
    ),
  );

  Future<bool> _enqueue(
    WorkspaceSnapshot? Function(WorkspaceSnapshot) command,
  ) {
    final operation = _tail.then((_) async {
      if (_disposed || _failed) return false;
      try {
        final before = _snapshot;
        final after = command(before);
        if (after == null) return true;
        await _store?.save(before, after);
        _snapshot = after;
        if (!_disposed) notifyListeners();
        return true;
      } catch (_) {
        _failed = true;
        if (!_disposed) notifyListeners();
        return false;
      }
    });
    _tail = operation.then((_) {});
    return operation;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
