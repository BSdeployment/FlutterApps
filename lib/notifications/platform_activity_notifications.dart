import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../execution/execution_engine.dart';
import '../l10n/app_localizations.dart';
import 'activity_notifications.dart';

final class PlatformActivityNotifications implements ActivityNotificationPort {
  static ActivityNotificationPort? create({
    required VoidCallback onOpenExecution,
    required ExecutionClock clock,
  }) => switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.windows when !kIsWeb =>
      PlatformActivityNotifications._(onOpenExecution, clock),
    _ => null,
  };

  PlatformActivityNotifications._(this._onOpenExecution, this._clock);

  static const _windowsChannel = MethodChannel(
    'time_manager/windows_notifications',
  );
  final _plugin = FlutterLocalNotificationsPlugin();
  final _signatures = <int, String>{};
  final _windowsUnscheduled = <int, DateTime>{};
  final VoidCallback _onOpenExecution;
  final ExecutionClock _clock;
  bool _handledActivation = false;
  Future<void>? _initializing;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> _initialize() async {
    final initialization = _initializing ??= _initializePlugin();
    try {
      await initialization;
    } catch (_) {
      _initializing = null;
      rethrow;
    }
  }

  Future<void> _initializePlugin() async {
    final ready = await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_timer_notification'),
        windows: WindowsInitializationSettings(
          appName: 'Time Manager',
          // These also identify the Start menu shortcut in the Windows runner.
          appUserModelId: 'TimeManager.Workspace.ActivityTimers',
          guid: '9bc37315-3d05-43f8-96dd-a6a1eab3a62e',
        ),
      ),
      onDidReceiveNotificationResponse: (_) => _activate(),
    );
    if (ready != true) throw StateError('Notification initialization failed');

    if (defaultTargetPlatform == TargetPlatform.android &&
        !_handledActivation) {
      // Android reports a launch from a notification separately from live taps.
      try {
        final launch = await _plugin.getNotificationAppLaunchDetails();
        if (launch?.didNotificationLaunchApp == true && !_handledActivation) {
          _activate();
        }
      } on PlatformException catch (error) {
        debugPrint('Could not read the notification launch details: $error');
      }
    }
  }

  void _activate() {
    _handledActivation = true;
    _onOpenExecution();
    if (defaultTargetPlatform == TargetPlatform.windows) {
      unawaited(_showWindowsWindow());
    }
  }

  Future<void> _showWindowsWindow() async {
    try {
      await _windowsChannel.invokeMethod<void>('showWindow');
    } catch (error) {
      debugPrint('Could not activate the Windows notification window: $error');
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _initialize();
      final android = _android;
      if (android == null) return true;
      if (await android.areNotificationsEnabled() == true) return true;
      return await android.requestNotificationsPermission() == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> synchronize(
    List<ActivityNotification> alerts,
    String language,
  ) async {
    await _initialize();
    final android = _android;
    final windows = defaultTargetPlatform == TargetPlatform.windows;
    final windowsHasSender =
        !windows ||
        await _windowsChannel.invokeMethod<bool>('hasSender') == true;
    final mode =
        android != null && await android.canScheduleExactNotifications() == true
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final locale = language.isEmpty
        ? PlatformDispatcher.instance.locale
        : Locale(language);
    final supported = AppLocalizations.supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    );
    final appLocale = supported ? locale : const Locale('en');
    final strings = lookupAppLocalizations(appLocale);
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'activity_end',
        strings.activityAlertTitle,
        importance: Importance.high,
        priority: Priority.high,
        visibility: NotificationVisibility.private,
        onlyAlertOnce: true,
        actions: [
          AndroidNotificationAction(
            'open_execution',
            strings.activityAlertOpen,
            showsUserInterface: true,
          ),
        ],
      ),
      windows: WindowsNotificationDetails(
        actions: [
          WindowsAction(
            arguments: 'open_execution',
            content: strings.activityAlertOpen,
          ),
        ],
      ),
    );
    final expected = {for (final alert in alerts) alert.id: alert};
    _windowsUnscheduled.removeWhere((id, _) => !expected.containsKey(id));
    final pending = {
      for (final request in await _plugin.pendingNotificationRequests())
        request.id: request.payload,
    };
    for (final id in {...pending.keys, ..._signatures.keys}) {
      if (!expected.containsKey(id)) {
        await _plugin.cancel(id: id);
        _signatures.remove(id);
      }
    }
    for (final alert in alerts) {
      if (alert.hasExpired) {
        // Windows creates the sender on the first immediate toast. Send the
        // activity's real alert when it expires, rather than a setup toast.
        if (_windowsUnscheduled[alert.id] == alert.deadline) {
          await _plugin.show(
            id: alert.id,
            title: strings.activityAlertTitle,
            body: alert.activityName,
            notificationDetails: details,
            payload: 'open_execution',
          );
          _windowsUnscheduled.remove(alert.id);
        }
        continue;
      }
      final now = DateTime.now();
      final deliveryDeadline = android == null
          ? alert.deadline
          : alert.wallDeadline(timerNow: _clock(), wallNow: now);
      if (!deliveryDeadline.isAfter(now)) continue;
      if (!windowsHasSender) {
        if (pending.containsKey(alert.id)) await _plugin.cancel(id: alert.id);
        _signatures.remove(alert.id);
        _windowsUnscheduled[alert.id] = alert.deadline;
        continue;
      }
      final signature =
          'open_execution/${alert.deadline.microsecondsSinceEpoch}/${strings.localeName}/${mode.name}';
      if (pending.containsKey(alert.id) &&
          _signatures[alert.id] == signature &&
          (pending[alert.id] == null || pending[alert.id] == signature)) {
        continue;
      }
      // Clear an earlier alert too, so extending can alert again under this ID.
      await _plugin.cancel(id: alert.id);
      // The native APIs accept whole seconds. Round up to avoid an early alert.
      final deadlineSecond =
          (deliveryDeadline.microsecondsSinceEpoch + 999999) ~/ 1000000;
      final nextSecond = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 1;
      final wholeSecond = deadlineSecond > nextSecond
          ? deadlineSecond
          : nextSecond;
      final scheduledDate = tz.TZDateTime.fromMillisecondsSinceEpoch(
        tz.UTC,
        wholeSecond * 1000,
      );
      await _plugin.zonedSchedule(
        id: alert.id,
        title: strings.activityAlertTitle,
        body: alert.activityName,
        scheduledDate: scheduledDate,
        notificationDetails: details,
        androidScheduleMode: mode,
        payload: signature,
      );
      if (windows) {
        final scheduled = await _plugin.pendingNotificationRequests();
        if (scheduledDate.isAfter(DateTime.now()) &&
            !scheduled.any((request) => request.id == alert.id)) {
          throw StateError('Windows did not queue the activity notification');
        }
      }
      _windowsUnscheduled.remove(alert.id);
      _signatures[alert.id] = signature;
    }
    if (alerts.isNotEmpty &&
        android != null &&
        await android.areNotificationsEnabled() != true) {
      throw StateError('Notifications are disabled');
    }
  }
}
