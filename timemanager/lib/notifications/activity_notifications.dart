import '../execution/execution_engine.dart';

abstract interface class ActivityNotificationPort {
  Future<void> synchronize(List<ActivityNotification> alerts, String language);
  Future<bool> requestPermission();
}

final class ActivityNotification {
  const ActivityNotification({
    required this.id,
    required this.activityName,
    required this.deadline,
    required this.hasExpired,
  });

  final int id;
  final String activityName;
  final DateTime deadline;
  final bool hasExpired;

  DateTime wallDeadline({
    required DateTime timerNow,
    required DateTime wallNow,
  }) => wallNow.add(deadline.difference(timerNow));

  static List<ActivityNotification> forSession(ExecutionSession? session) {
    if (session == null) return const [];
    final ids = <int>{};
    final alerts = <ActivityNotification>[];
    for (final activity in session.livePlan.activities) {
      if (!activity.notifyAtEnd) continue;
      final run = session.runs[activity.id];
      if (run == null || run.result != null) continue;
      final deadline = run.deadline ?? run.expiredAt;
      if (deadline == null) continue;
      var id = _notificationId('${session.id}/${activity.id}');
      while (!ids.add(id)) {
        id = (id + 1) & 0x7fffffff;
      }
      alerts.add(
        ActivityNotification(
          id: id,
          activityName: activity.name,
          deadline: deadline,
          hasExpired: run.isPending,
        ),
      );
    }
    return alerts;
  }

  static int _notificationId(String key) {
    var hash = 0x811c9dc5;
    for (final unit in key.codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}
