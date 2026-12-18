part of 'execution_engine.dart';

/// Stable value encoding for the local storage adapter.
abstract final class ExecutionCodec {
  static Map<String, Object?> plan(BlockPlan value) => {
    'id': value.id,
    'name': value.name,
    'budget': value.budget?.inMicroseconds,
    'activities': [
      for (final activity in value.activities)
        {
          'id': activity.id,
          'name': activity.name,
          'duration': activity.duration?.inMicroseconds,
          'startMode': activity.startMode.name,
          if (activity.notifyAtEnd) 'notifyAtEnd': true,
        },
    ],
  };

  static BlockPlan readPlan(Map<String, Object?> json) => BlockPlan(
    id: json['id'] as String,
    name: json['name'] as String,
    budget: _duration(json['budget']),
    activities: (json['activities'] as List<Object?>).map((value) {
      final item = _map(value);
      return PlannedActivity(
        id: item['id'] as String,
        name: item['name'] as String,
        duration: _duration(item['duration']),
        startMode: StartMode.values.byName(item['startMode'] as String),
        notifyAtEnd:
            item['notifyAtEnd'] as bool? ??
            (item['endAlert'] == 'sound' || item['endAlert'] == 'vibration'),
      );
    }),
  );

  static Map<String, Object?> session(ExecutionSession value) => {
    'id': value.id,
    'original': plan(value.originalPlan),
    'live': plan(value.livePlan),
    'started': _timestamp(value.startedAt),
    'closed': _timestamp(value.closedAt),
    'budget': value.budget?.inMicroseconds,
    'budgetExpired': _timestamp(value.budgetExpiredAt),
    'automaticHeld': value.automaticHeld,
    'pauses': value.pauses.map(_pause).toList(),
    'runs': {
      for (final entry in value.runs.entries) entry.key: _run(entry.value),
    },
  };

  static ExecutionSession readSession(Map<String, Object?> json) =>
      ExecutionSession._(
        id: json['id'] as int,
        originalPlan: readPlan(_map(json['original'])),
        livePlan: readPlan(_map(json['live'])),
        startedAt: _instant(json['started'])!,
        closedAt: _instant(json['closed']),
        budget: _duration(json['budget']),
        budgetExpiredAt: _instant(json['budgetExpired']),
        automaticHeld: json['automaticHeld'] as bool,
        pauses: _readPauses(json['pauses']),
        runs: {
          for (final entry in _map(json['runs']).entries)
            entry.key: _readRun(_map(entry.value)),
        },
      );

  static Map<String, Object?> _run(ActivityRun value) => {
    'started': _timestamp(value.startedAt),
    'budget': value.budget?.inMicroseconds,
    'expired': _timestamp(value.expiredAt),
    'result': value.result?.name,
    'resolved': _timestamp(value.resolvedAt),
    'notes': value.notes,
    'accumulated': value._accumulated.inMicroseconds,
    'ticking': _timestamp(value._tickingSince),
    'pauses': value.pauses.map(_pause).toList(),
  };

  static ActivityRun _readRun(Map<String, Object?> json) => ActivityRun._(
    startedAt: _instant(json['started']),
    budget: _duration(json['budget']),
    expiredAt: _instant(json['expired']),
    result: switch (json['result']) {
      final String name => ActivityResult.values.byName(name),
      _ => null,
    },
    resolvedAt: _instant(json['resolved']),
    notes: json['notes'] as String?,
    accumulated: _duration(json['accumulated'])!,
    tickingSince: _instant(json['ticking']),
    pauses: _readPauses(json['pauses']),
  );

  static Map<String, Object?> _pause(PauseInterval value) => {
    'start': _timestamp(value.start),
    'end': _timestamp(value.end),
    'mode': value.mode.name,
    'byBlock': value.byBlock,
  };

  static Iterable<PauseInterval> _readPauses(Object? json) =>
      (json as List<Object?>).map((value) {
        final item = _map(value);
        return PauseInterval(
          _instant(item['start'])!,
          PauseMode.values.byName(item['mode'] as String),
          end: _instant(item['end']),
          byBlock: item['byBlock'] as bool,
        );
      });

  static Map<String, Object?> _map(Object? value) =>
      value as Map<String, Object?>;

  static int? _timestamp(DateTime? value) => value?.microsecondsSinceEpoch;

  static DateTime? _instant(Object? value) => value == null
      ? null
      : DateTime.fromMicrosecondsSinceEpoch(value as int, isUtc: true);

  static Duration? _duration(Object? value) =>
      value == null ? null : Duration(microseconds: value as int);
}
