typedef ExecutionClock = DateTime Function();

enum ActivityResult { completed, notDone }

final class PlannedActivity {
  PlannedActivity({
    required this.id,
    required this.name,
    required this.duration,
  }) {
    if (duration <= Duration.zero) {
      throw ArgumentError.value(duration, 'duration', 'Must be positive');
    }
  }

  final String id;
  final String name;
  final Duration duration;
}

final class BlockPlan {
  BlockPlan({required this.name, required Iterable<PlannedActivity> activities})
    : activities = List.unmodifiable(activities) {
    if (this.activities.map((activity) => activity.id).toSet().length !=
        this.activities.length) {
      throw ArgumentError('Activity IDs must be unique within a plan');
    }
  }

  final String name;
  final List<PlannedActivity> activities;
}

final class ActivityRun {
  const ActivityRun._({
    required this.startedAt,
    required this.deadline,
    this.expiredAt,
    this.result,
    this.resolvedAt,
  });

  final DateTime startedAt;
  final DateTime deadline;
  final DateTime? expiredAt;
  final ActivityResult? result;
  final DateTime? resolvedAt;

  bool get isRunning => expiredAt == null;
  bool get isPending => expiredAt != null && result == null;

  Duration remainingAt(DateTime now) {
    final remaining = deadline.difference(now);
    return isRunning && remaining > Duration.zero ? remaining : Duration.zero;
  }
}

final class ExecutionSession {
  ExecutionSession._({
    required this.id,
    required this.originalPlan,
    required this.startedAt,
    Map<String, ActivityRun> runs = const {},
    this.closedAt,
  }) : runs = Map.unmodifiable(runs);

  final int id;
  final BlockPlan originalPlan;
  final DateTime startedAt;
  final Map<String, ActivityRun> runs;
  final DateTime? closedAt;

  bool get hasPendingDecision => runs.values.any((run) => run.isPending);
  bool get hasRunningActivity => runs.values.any((run) => run.isRunning);

  PlannedActivity? get nextActivity {
    for (final activity in originalPlan.activities) {
      if (!runs.containsKey(activity.id)) return activity;
    }
    return null;
  }

  ExecutionSession _withRuns(Map<String, ActivityRun> newRuns) =>
      ExecutionSession._(
        id: id,
        originalPlan: originalPlan,
        startedAt: startedAt,
        runs: newRuns,
      );
}

/// Owns the execution state. Each command reconciles deadlines before acting.
final class ExecutionEngine {
  ExecutionEngine({required this._clock});

  ExecutionEngine.restore({
    required this._clock,
    required ExecutionSession session,
  }) : _nextSessionId = session.id + 1 {
    if (session.closedAt == null) {
      _activeSession = session;
      refresh();
    } else {
      _closedSessions.add(session);
    }
  }

  final ExecutionClock _clock;
  final List<ExecutionSession> _closedSessions = [];
  ExecutionSession? _activeSession;
  int _nextSessionId = 1;

  ExecutionSession? get activeSession => _activeSession;
  List<ExecutionSession> get closedSessions =>
      List.unmodifiable(_closedSessions);

  bool startSession(BlockPlan plan) {
    final now = _clock().toUtc();
    _reconcile(now);
    if (_activeSession != null) return false;
    _activeSession = ExecutionSession._(
      id: _nextSessionId++,
      originalPlan: plan,
      startedAt: now,
    );
    return true;
  }

  bool startActivity(String activityId) {
    final now = _clock().toUtc();
    _reconcile(now);
    final session = _activeSession;
    if (session == null ||
        session.hasPendingDecision ||
        session.runs.containsKey(activityId)) {
      return false;
    }
    for (final activity in session.originalPlan.activities) {
      if (activity.id != activityId) continue;
      _activeSession = session._withRuns({
        ...session.runs,
        activityId: ActivityRun._(
          startedAt: now,
          deadline: now.add(activity.duration),
        ),
      });
      return true;
    }
    return false;
  }

  bool resolveActivity(String activityId, ActivityResult result) {
    final now = _clock().toUtc();
    _reconcile(now);
    final session = _activeSession;
    final run = session?.runs[activityId];
    if (session == null || run == null || !run.isPending) return false;
    _activeSession = session._withRuns({
      ...session.runs,
      activityId: ActivityRun._(
        startedAt: run.startedAt,
        deadline: run.deadline,
        expiredAt: run.expiredAt,
        result: result,
        resolvedAt: now,
      ),
    });
    return true;
  }

  bool closeSession() {
    final now = _clock().toUtc();
    _reconcile(now);
    final session = _activeSession;
    if (session == null ||
        session.hasRunningActivity ||
        session.hasPendingDecision) {
      return false;
    }
    _closedSessions.add(
      ExecutionSession._(
        id: session.id,
        originalPlan: session.originalPlan,
        startedAt: session.startedAt,
        runs: session.runs,
        closedAt: now,
      ),
    );
    _activeSession = null;
    return true;
  }

  void refresh() => _reconcile(_clock().toUtc());

  void _reconcile(DateTime now) {
    final session = _activeSession;
    if (session == null) return;
    Map<String, ActivityRun>? updatedRuns;
    for (final entry in session.runs.entries) {
      final run = entry.value;
      if (!run.isRunning || now.isBefore(run.deadline)) continue;
      updatedRuns ??= Map.of(session.runs);
      updatedRuns[entry.key] = ActivityRun._(
        startedAt: run.startedAt,
        deadline: run.deadline,
        expiredAt: run.deadline,
      );
    }
    if (updatedRuns != null) _activeSession = session._withRuns(updatedRuns);
  }
}
