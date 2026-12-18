part 'execution_codec.dart';

typedef ExecutionClock = DateTime Function();

enum ActivityResult { completed, notDone, deferred }

enum StartMode { manual, automatic }

enum PauseMode { frozen, continuing }

final class PlannedActivity {
  PlannedActivity({
    required this.id,
    required this.name,
    this.duration,
    this.startMode = StartMode.manual,
    bool notifyAtEnd = false,
  }) : notifyAtEnd = duration != null && notifyAtEnd {
    if (duration case final value? when value <= Duration.zero) {
      throw ArgumentError.value(value, 'duration', 'Must be positive');
    }
  }

  final String id;
  final String name;
  final Duration? duration;
  final StartMode startMode;
  final bool notifyAtEnd;
}

final class BlockPlan {
  BlockPlan({
    this.id = '',
    required this.name,
    this.budget,
    required Iterable<PlannedActivity> activities,
  }) : activities = List.unmodifiable(activities) {
    if (budget case final value? when value <= Duration.zero) {
      throw ArgumentError.value(value, 'budget', 'Must be positive');
    }
    if (this.activities.map((activity) => activity.id).toSet().length !=
        this.activities.length) {
      throw ArgumentError('Activity IDs must be unique within a plan');
    }
  }

  final String id;
  final String name;
  final Duration? budget;
  final List<PlannedActivity> activities;

  BlockPlan withActivities(Iterable<PlannedActivity> activities) =>
      BlockPlan(id: id, name: name, budget: budget, activities: activities);
}

final class PauseInterval {
  const PauseInterval(this.start, this.mode, {this.end, this.byBlock = false});

  final DateTime start;
  final PauseMode mode;
  final DateTime? end;
  final bool byBlock;

  PauseInterval close(DateTime at) =>
      PauseInterval(start, mode, end: at, byBlock: byBlock);
}

final class ActivityRun {
  ActivityRun._({
    this.startedAt,
    this.budget,
    this.expiredAt,
    this.result,
    this.resolvedAt,
    this.notes,
    this._accumulated = Duration.zero,
    this._tickingSince,
    Iterable<PauseInterval> pauses = const [],
  }) : pauses = List.unmodifiable(pauses);

  final DateTime? startedAt;
  final Duration? budget;
  final DateTime? expiredAt;
  final ActivityResult? result;
  final DateTime? resolvedAt;
  final String? notes;
  final List<PauseInterval> pauses;
  final Duration _accumulated;
  final DateTime? _tickingSince;

  bool get isUnfinished =>
      startedAt != null && expiredAt == null && result == null;
  bool get isRunning => isUnfinished && !isPaused;
  bool get isPending => expiredAt != null && result == null;
  bool get isPaused => pauses.any((pause) => pause.end == null);
  bool get isFrozen => isPaused && _tickingSince == null;
  DateTime? get deadline {
    final since = _tickingSince;
    final limit = budget;
    return since == null || limit == null
        ? null
        : since.add(limit - _accumulated);
  }

  Duration elapsedAt(DateTime now) => _accumulated + _since(_tickingSince, now);

  Duration remainingAt(DateTime now) {
    final limit = budget;
    if (limit == null || !isUnfinished) return Duration.zero;
    return _nonnegative(limit - elapsedAt(now));
  }

  ActivityRun _withPauses(DateTime now, List<PauseInterval> intervals) {
    final frozen = intervals.any(
      (pause) => pause.end == null && pause.mode == PauseMode.frozen,
    );
    return ActivityRun._(
      startedAt: startedAt,
      budget: budget,
      accumulated: elapsedAt(now),
      tickingSince: frozen ? null : now,
      pauses: intervals,
    );
  }

  ActivityRun _expire(DateTime at) => ActivityRun._(
    startedAt: startedAt,
    budget: budget,
    expiredAt: at,
    accumulated: elapsedAt(at),
    pauses: _closePauses(pauses, at),
  );

  ActivityRun _finish(DateTime at, ActivityResult outcome, String? note) =>
      ActivityRun._(
        startedAt: startedAt,
        budget: budget,
        expiredAt: expiredAt,
        result: outcome,
        resolvedAt: at,
        notes: note == null || note.trim().isEmpty ? null : note.trim(),
        accumulated: elapsedAt(at),
        pauses: _closePauses(pauses, at),
      );

  ActivityRun _extend(
    DateTime at,
    Duration extra, {
    required bool blockPaused,
  }) {
    final limit = (budget ?? Duration.zero) + extra;
    return ActivityRun._(
      startedAt: startedAt,
      budget: limit,
      accumulated: _accumulated,
      tickingSince: isPending && !blockPaused ? at : _tickingSince,
      pauses: [
        ...pauses,
        if (isPending && blockPaused)
          PauseInterval(at, PauseMode.frozen, byBlock: true),
      ],
    );
  }
}

Duration _since(DateTime? since, DateTime now) =>
    since == null ? Duration.zero : _nonnegative(now.difference(since));

Duration _nonnegative(Duration duration) =>
    duration.isNegative ? Duration.zero : duration;

List<PauseInterval> _closePauses(List<PauseInterval> pauses, DateTime at) => [
  for (final pause in pauses) pause.end == null ? pause.close(at) : pause,
];

final class ExecutionSession {
  ExecutionSession._({
    required this.id,
    required this.originalPlan,
    required this.startedAt,
    BlockPlan? livePlan,
    Map<String, ActivityRun> runs = const {},
    this.closedAt,
    this.budget,
    this.budgetExpiredAt,
    this.automaticHeld = false,
    Iterable<PauseInterval> pauses = const [],
  }) : livePlan = livePlan ?? originalPlan,
       runs = Map.unmodifiable(runs),
       pauses = List.unmodifiable(pauses);

  final int id;
  final BlockPlan originalPlan;
  final BlockPlan livePlan;
  final DateTime startedAt;
  final Map<String, ActivityRun> runs;
  final DateTime? closedAt;
  final Duration? budget;
  final DateTime? budgetExpiredAt;
  final bool automaticHeld;
  final List<PauseInterval> pauses;

  bool get isPaused => pauses.isNotEmpty && pauses.last.end == null;
  bool get hasPendingActivity => runs.values.any((run) => run.isPending);
  bool get hasPendingDecision => budgetExpiredAt != null || hasPendingActivity;
  bool get hasRunningActivity => runs.values.any((run) => run.isRunning);
  bool get hasUnfinishedRun => runs.values.any((run) => run.isUnfinished);
  bool get canStartActivity =>
      closedAt == null && !isPaused && !hasPendingDecision;

  Iterable<PlannedActivity> get futureActivities =>
      livePlan.activities.where((activity) => !runs.containsKey(activity.id));

  PlannedActivity? get nextActivity => futureActivities.firstOrNull;

  Duration elapsedAt(DateTime now) {
    final end = closedAt ?? now;
    var elapsed = _since(startedAt, end);
    for (final pause in pauses) {
      if (pause.mode == PauseMode.frozen) {
        elapsed -= _since(pause.start, pause.end ?? end);
      }
    }
    return _nonnegative(elapsed);
  }

  ExecutionSession? _withoutActivity(String activityId) {
    final remaining = livePlan.activities
        .where((activity) => activity.id != activityId)
        .toList();
    if (remaining.length == livePlan.activities.length) return null;
    return _update(
      originalPlan: originalPlan.withActivities(
        originalPlan.activities.where((activity) => activity.id != activityId),
      ),
      livePlan: livePlan.withActivities(remaining),
      runs: Map.of(runs)..remove(activityId),
    );
  }

  DateTime? _budgetDeadline() {
    final limit = budget;
    if (limit == null || (isPaused && pauses.last.mode == PauseMode.frozen)) {
      return null;
    }
    var deadline = startedAt.add(limit);
    for (final pause in pauses) {
      if (pause.mode == PauseMode.frozen) {
        deadline = deadline.add(pause.end!.difference(pause.start));
      }
    }
    return deadline;
  }

  DateTime? _dueBudgetAt(DateTime now) {
    if (budgetExpiredAt != null ||
        (!hasUnfinishedRun && nextActivity == null)) {
      return null;
    }
    final deadline = _budgetDeadline();
    return deadline != null && !now.isBefore(deadline) ? deadline : null;
  }

  bool hasDeadlineAt(DateTime now) =>
      _dueBudgetAt(now) != null ||
      runs.values.any((run) {
        final deadline = run.deadline;
        return deadline != null && !now.isBefore(deadline);
      });

  ExecutionSession _update({
    BlockPlan? originalPlan,
    BlockPlan? livePlan,
    Map<String, ActivityRun>? runs,
    DateTime? closedAt,
    Duration? budget,
    DateTime? budgetExpiredAt,
    bool clearBudgetDecision = false,
    bool? automaticHeld,
    List<PauseInterval>? pauses,
  }) => ExecutionSession._(
    id: id,
    originalPlan: originalPlan ?? this.originalPlan,
    livePlan: livePlan ?? this.livePlan,
    startedAt: startedAt,
    runs: runs ?? this.runs,
    closedAt: closedAt ?? this.closedAt,
    budget: budget ?? this.budget,
    budgetExpiredAt: clearBudgetDecision
        ? null
        : budgetExpiredAt ?? this.budgetExpiredAt,
    automaticHeld: automaticHeld ?? this.automaticHeld,
    pauses: pauses ?? this.pauses,
  );
}

/// A single command owner. Deadlines are reconciled before applying commands.
final class ExecutionEngine {
  ExecutionEngine({required this._clock}) : _nextSessionId = 1;

  ExecutionEngine.restore({
    required ExecutionClock clock,
    required ExecutionSession session,
  }) : this.fromSessions(
         clock: clock,
         active: session.closedAt == null ? session : null,
         closed: session.closedAt == null ? const [] : [session],
       );

  ExecutionEngine.fromSessions({
    required this._clock,
    ExecutionSession? active,
    Iterable<ExecutionSession> closed = const [],
    int firstSessionId = 1,
  }) : _activeSession = active,
       _nextSessionId = firstSessionId {
    _closedSessions.addAll(closed);
    for (final id in [
      if (active != null) active.id,
      ...closed.map((session) => session.id),
    ]) {
      if (id >= _nextSessionId) _nextSessionId = id + 1;
    }
    refresh();
  }

  final ExecutionClock _clock;
  final List<ExecutionSession> _closedSessions = [];
  ExecutionSession? _activeSession;
  int _nextSessionId;

  ExecutionSession? get activeSession => _activeSession;
  List<ExecutionSession> get closedSessions =>
      List.unmodifiable(_closedSessions);

  bool deleteSession(int sessionId) {
    if (_activeSession?.id == sessionId) {
      _activeSession = null;
      return true;
    }
    final index = _closedSessions.indexWhere(
      (session) => session.id == sessionId,
    );
    if (index == -1) return false;
    _closedSessions.removeAt(index);
    return true;
  }

  bool deleteActivity(int sessionId, String activityId) {
    _reconcileNow();
    final active = _activeSession;
    if (active != null && active.id == sessionId) {
      final updated = active._withoutActivity(activityId);
      if (updated == null) return false;
      _activeSession = updated;
      return true;
    }
    final index = _closedSessions.indexWhere(
      (session) => session.id == sessionId,
    );
    if (index == -1) return false;
    final updated = _closedSessions[index]._withoutActivity(activityId);
    if (updated == null) return false;
    _closedSessions[index] = updated;
    return true;
  }

  bool startSession(BlockPlan plan) {
    final now = _reconcileNow();
    if (_activeSession != null) return false;
    _activeSession = ExecutionSession._(
      id: _nextSessionId++,
      originalPlan: plan,
      startedAt: now,
      budget: plan.budget,
    );
    _startNextAutomatic(now);
    return true;
  }

  bool startActivity(String id) {
    final now = _reconcileNow();
    final session = _activeSession;
    if (session == null || !session.canStartActivity) return false;
    for (final activity in session.futureActivities) {
      if (activity.id != id) continue;
      _start(session, activity, now);
      return true;
    }
    return false;
  }

  bool advanceAutomatic() {
    final now = _reconcileNow();
    return _startNextAutomatic(now, releaseHold: true);
  }

  void _start(
    ExecutionSession session,
    PlannedActivity activity,
    DateTime now,
  ) {
    _activeSession = session._update(
      automaticHeld: false,
      runs: {
        ...session.runs,
        activity.id: ActivityRun._(
          startedAt: now,
          budget: activity.duration,
          tickingSince: now,
        ),
      },
    );
  }

  bool _startNextAutomatic(DateTime now, {bool releaseHold = false}) {
    final session = _activeSession;
    final next = session?.nextActivity;
    if (session == null ||
        !session.canStartActivity ||
        session.hasUnfinishedRun ||
        (session.automaticHeld && !releaseHold) ||
        next == null ||
        next.startMode != StartMode.automatic) {
      return false;
    }
    _start(session, next, now);
    return true;
  }

  bool pauseActivity(String id, PauseMode mode) {
    final now = _reconcileNow();
    final session = _activeSession;
    final run = session?.runs[id];
    if (session == null || session.isPaused || run == null || !run.isRunning) {
      return false;
    }
    _setRun(
      session,
      id,
      run._withPauses(now, [...run.pauses, PauseInterval(now, mode)]),
    );
    return true;
  }

  bool resumeActivity(String id) {
    final now = _reconcileNow();
    final session = _activeSession;
    final run = session?.runs[id];
    if (session == null ||
        session.isPaused ||
        run == null ||
        !run.isUnfinished ||
        !run.isPaused) {
      return false;
    }
    _setRun(session, id, run._withPauses(now, _closePauses(run.pauses, now)));
    return true;
  }

  bool pauseSession(PauseMode mode) {
    final now = _reconcileNow();
    final session = _activeSession;
    if (session == null || session.isPaused) return false;
    _activeSession = session._update(
      pauses: [...session.pauses, PauseInterval(now, mode)],
      runs: {
        for (final entry in session.runs.entries)
          entry.key: entry.value.isUnfinished
              ? entry.value._withPauses(now, [
                  ...entry.value.pauses,
                  PauseInterval(now, PauseMode.frozen, byBlock: true),
                ])
              : entry.value,
      },
    );
    return true;
  }

  bool resumeSession() {
    final now = _reconcileNow();
    final session = _activeSession;
    if (session == null || !session.isPaused) return false;
    _activeSession = session._update(
      pauses: _closePauses(session.pauses, now),
      runs: {
        for (final entry in session.runs.entries)
          entry.key: entry.value.isUnfinished
              ? entry.value._withPauses(now, [
                  for (final pause in entry.value.pauses)
                    pause.byBlock && pause.end == null
                        ? pause.close(now)
                        : pause,
                ])
              : entry.value,
      },
    );
    _startNextAutomatic(now);
    return true;
  }

  bool extendActivity(String id, Duration extra) {
    final now = _reconcileNow();
    final session = _activeSession;
    final run = session?.runs[id];
    if (session == null ||
        run == null ||
        run.budget == null ||
        (!run.isUnfinished && !run.isPending) ||
        extra <= Duration.zero) {
      return false;
    }
    _setRun(
      session,
      id,
      run._extend(now, extra, blockPaused: session.isPaused),
    );
    return true;
  }

  bool extendSession(Duration extra) {
    final now = _reconcileNow();
    final session = _activeSession;
    final budget = session?.budget;
    if (session == null || budget == null || extra <= Duration.zero) {
      return false;
    }
    final base = session.budgetExpiredAt == null
        ? budget
        : session.elapsedAt(now);
    _activeSession = session._update(
      budget: base + extra,
      clearBudgetDecision: true,
    );
    _startNextAutomatic(now);
    return true;
  }

  bool resolveActivity(
    String id,
    ActivityResult result, {
    String? notes,
    bool advance = true,
  }) => _finish(id, result, notes: notes, advance: advance, pendingOnly: true);

  bool finishActivity(
    String id,
    ActivityResult result, {
    String? notes,
    bool advance = false,
  }) => _finish(id, result, notes: notes, advance: advance, pendingOnly: false);

  bool _finish(
    String id,
    ActivityResult result, {
    required String? notes,
    required bool advance,
    required bool pendingOnly,
  }) {
    final now = _reconcileNow();
    final session = _activeSession;
    final run = session?.runs[id];
    if (session == null ||
        run == null ||
        result == ActivityResult.deferred ||
        (!run.isPending && (pendingOnly || !run.isUnfinished))) {
      return false;
    }
    _activeSession = session._update(
      automaticHeld: !advance,
      runs: {...session.runs, id: run._finish(now, result, notes)},
    );
    if (advance) _startNextAutomatic(now);
    return true;
  }

  bool updateFutureActivities(Iterable<PlannedActivity> future) {
    _reconcileNow();
    final session = _activeSession;
    if (session == null) return false;
    final replacement = List<PlannedActivity>.of(future);
    final ids = replacement.map((activity) => activity.id).toSet();
    if (ids.length != replacement.length || ids.any(session.runs.containsKey)) {
      return false;
    }
    // Keep started activities in their original relative order. Replace only future slots.
    final upcoming = replacement.iterator;
    final updated = [
      for (final activity in session.livePlan.activities)
        if (session.runs.containsKey(activity.id))
          activity
        else if (upcoming.moveNext())
          upcoming.current,
    ];
    while (upcoming.moveNext()) {
      updated.add(upcoming.current);
    }
    _activeSession = session._update(
      livePlan: session.livePlan.withActivities(updated),
    );
    return true;
  }

  bool closeSession({ActivityResult? unfinishedResult}) {
    final now = _reconcileNow();
    final session = _activeSession;
    if (session == null ||
        session.hasPendingActivity ||
        session.hasUnfinishedRun) {
      return false;
    }
    final future = session.futureActivities;
    if (future.isNotEmpty &&
        unfinishedResult != ActivityResult.notDone &&
        unfinishedResult != ActivityResult.deferred) {
      return false;
    }
    _closedSessions.add(
      session._update(
        closedAt: now,
        clearBudgetDecision: true,
        pauses: _closePauses(session.pauses, now),
        runs: {
          ...session.runs,
          for (final activity in future)
            activity.id: ActivityRun._(
              budget: activity.duration,
              result: unfinishedResult,
              resolvedAt: now,
            ),
        },
      ),
    );
    _activeSession = null;
    return true;
  }

  void refresh() => _reconcileNow();

  DateTime _reconcileNow() {
    final now = _clock().toUtc();
    final session = _activeSession;
    if (session == null) return now;
    Map<String, ActivityRun>? runs;
    for (final entry in session.runs.entries) {
      final deadline = entry.value.deadline;
      if (deadline == null || now.isBefore(deadline)) continue;
      runs ??= Map.of(session.runs);
      runs[entry.key] = entry.value._expire(deadline);
    }
    final expired = session._dueBudgetAt(now);
    if (runs != null || expired != null) {
      _activeSession = session._update(runs: runs, budgetExpiredAt: expired);
    }
    return now;
  }

  void _setRun(ExecutionSession session, String id, ActivityRun run) {
    _activeSession = session._update(runs: {...session.runs, id: run});
  }
}
