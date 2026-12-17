import 'package:flutter_test/flutter_test.dart';
import 'package:time_manager/execution/execution_engine.dart';
import 'package:time_manager/notifications/activity_notifications.dart';
import 'package:time_manager/workspace/workspace.dart';

void main() {
  test('maps the remaining timer time onto the device clock', () {
    final timerNow = DateTime.utc(2026, 12, 17, 7, 13, 6);
    final wallNow = DateTime.utc(2026, 12, 17, 11, 3, 6);
    final alert = ActivityNotification(
      id: 1,
      activityName: 'Test timer',
      deadline: timerNow.add(const Duration(minutes: 1)),
      hasExpired: false,
    );

    expect(
      alert.wallDeadline(timerNow: timerNow, wallNow: wallNow),
      wallNow.add(const Duration(minutes: 1)),
    );
    expect(
      alert.wallDeadline(timerNow: timerNow, wallNow: timerNow),
      alert.deadline,
    );
  });

  test('reconciles activity alerts with timer changes and deletion', () async {
    var now = DateTime.utc(2026, 12, 15, 10);
    final alerts = _RecordingNotifications();
    final workspace = Workspace(clock: () => now, notifications: alerts);
    addTearDown(workspace.dispose);
    await workspace.load();
    final plan = BlockPlan(
      name: 'Morning',
      activities: [
        PlannedActivity(
          id: 'read',
          name: 'Read',
          duration: const Duration(minutes: 2),
          notifyAtEnd: true,
        ),
        PlannedActivity(
          id: 'quiet',
          name: 'Quiet',
          duration: const Duration(minutes: 1),
        ),
      ],
    );

    await workspace.execute((engine) => engine.startSession(plan));
    expect(alerts.latest, isEmpty);
    await workspace.execute((engine) => engine.startActivity('read'));
    await workspace.execute((engine) => engine.startActivity('quiet'));
    final scheduled = alerts.latest.single;
    expect(scheduled.deadline, now.add(const Duration(minutes: 2)));

    await workspace.execute(
      (engine) => engine.pauseActivity('read', PauseMode.continuing),
    );
    expect(alerts.latest.single.deadline, scheduled.deadline);
    await workspace.execute((engine) => engine.resumeActivity('read'));
    await workspace.execute((engine) => engine.pauseSession(PauseMode.frozen));
    expect(alerts.latest, isEmpty);
    now = now.add(const Duration(seconds: 30));
    await workspace.execute((engine) => engine.resumeSession());
    expect(alerts.latest.single.id, scheduled.id);
    expect(alerts.latest.single.deadline, now.add(const Duration(minutes: 2)));

    now = now.add(const Duration(minutes: 2));
    await workspace.reconcile();
    expect(alerts.latest.single.hasExpired, isTrue);
    expect(workspace.snapshot.active!.runs['read']!.result, isNull);
    await workspace.execute(
      (engine) => engine.extendActivity('read', const Duration(minutes: 1)),
    );
    expect(alerts.latest.single.hasExpired, isFalse);
    expect(alerts.latest.single.deadline, now.add(const Duration(minutes: 1)));
    final sessionId = workspace.snapshot.active!.id;
    await workspace.execute(
      (engine) => engine.deleteActivity(sessionId, 'read'),
    );
    expect(alerts.latest, isEmpty);
  });

  test('notification flags round-trip and preserve legacy choices', () {
    final plan = BlockPlan(
      name: 'Block',
      activities: [
        PlannedActivity(
          id: 'old',
          name: 'Old',
          duration: const Duration(minutes: 1),
        ),
        PlannedActivity(
          id: 'new',
          name: 'New',
          duration: const Duration(minutes: 1),
          notifyAtEnd: true,
        ),
        PlannedActivity(id: 'open', name: 'Open', notifyAtEnd: true),
      ],
    );
    final encoded = ExecutionCodec.plan(plan);
    expect(
      ExecutionCodec.readPlan(encoded).activities
          .map((item) => item.notifyAtEnd),
      [false, true, false],
    );
    final legacy = ExecutionCodec.readPlan({
      ...encoded,
      'activities': [
        for (final choice in ['off', 'sound', 'vibration'])
          {
            'id': choice,
            'name': choice,
            'duration': Duration.microsecondsPerMinute,
            'startMode': 'manual',
            'endAlert': choice,
          },
      ],
    });
    expect(legacy.activities.map((item) => item.notifyAtEnd), [
      false,
      true,
      true,
    ]);
  });
}

final class _RecordingNotifications implements ActivityNotificationPort {
  List<ActivityNotification> latest = const [];

  @override
  Future<void> synchronize(
    List<ActivityNotification> alerts,
    String language,
  ) async {
    latest = alerts;
  }

  @override
  Future<bool> requestPermission() async => true;
}
