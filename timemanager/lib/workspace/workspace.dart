import 'package:flutter/foundation.dart';

import '../execution/execution_engine.dart';
import '../notifications/activity_notifications.dart';
import 'local_store.dart';

/// Serializes commands and publishes state only after the local commit succeeds.
final class Workspace extends ChangeNotifier {
  Workspace({required this.clock, this._store, this.notifications});

  final ExecutionClock clock;
  final LocalStore? _store;
  final ActivityNotificationPort? notifications;
  WorkspaceSnapshot _snapshot = const WorkspaceSnapshot();
  Future<void> _tail = Future.value();
  bool _failed = false;
  bool _notificationIssue = false;
  bool _disposed = false;

  WorkspaceSnapshot get snapshot => _snapshot;
  bool get failed => _failed;
  bool get notificationIssue => _notificationIssue;

  Future<void> get settled => _tail;

  Future<void> reconcile() async {
    if (_snapshot.active?.hasDeadlineAt(clock()) ?? false) {
      await execute((_) => true);
    }
  }

  Future<void> refreshNotifications() async {
    if (notifications != null) {
      await _enqueue((_) => null, refreshAlerts: true);
    }
  }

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
    await refreshNotifications();
    if (!_disposed) notifyListeners();
  }

  Future<bool> execute(bool Function(ExecutionEngine engine) command) {
    var accepted = false;
    return _enqueue((before) {
      final engine = ExecutionEngine.fromSessions(
        clock: clock,
        active: before.active,
        closed: before.history,
        // Keep IDs increasing even after the newest execution is deleted.
        firstSessionId: before.revision + 1,
      );
      accepted = command(engine);
      final history = engine.closedSessions;
      if (identical(engine.activeSession, before.active) &&
          listEquals(history, before.history)) {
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

  Future<bool> deleteFromPlan(String planId, {String? activityId}) =>
      _enqueue((before) {
        final plan = before.plans[planId];
        if (plan == null) return null;
        final plans = Map.of(before.plans);
        if (activityId == null) {
          plans.remove(planId);
        } else {
          final remaining = plan.activities
              .where((activity) => activity.id != activityId)
              .toList();
          if (remaining.length == plan.activities.length) return null;
          plans[planId] = plan.withActivities(remaining);
        }
        return WorkspaceSnapshot(
          revision: before.revision + 1,
          plans: Map.unmodifiable(plans),
          active: before.active,
          history: before.history,
          preferences: before.preferences,
        );
      });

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
    WorkspaceSnapshot? Function(WorkspaceSnapshot) command, {
    bool refreshAlerts = false,
  }) {
    final operation = _tail.then((_) async {
      if (_disposed || _failed) return false;
      try {
        final before = _snapshot;
        final after = command(before);
        if (after != null) {
          await _store?.save(before, after);
          _snapshot = after;
        }
        final hadNotificationIssue = _notificationIssue;
        if (refreshAlerts ||
            !identical(before.active, _snapshot.active) ||
            before.preferences.language != _snapshot.preferences.language) {
          await _synchronizeNotifications();
        }
        if (!_disposed &&
            (after != null || hadNotificationIssue != _notificationIssue)) {
          notifyListeners();
        }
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

  Future<void> _synchronizeNotifications() async {
    final port = notifications;
    if (port == null) return;
    final alerts = ActivityNotification.forSession(_snapshot.active);
    try {
      await port.synchronize(alerts, _snapshot.preferences.language);
      _notificationIssue = false;
    } catch (_) {
      _notificationIssue = alerts.isNotEmpty;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
