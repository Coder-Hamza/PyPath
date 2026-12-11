import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Outcome of trying to turn the daily reminder on.
enum ReminderResult { scheduled, permissionDenied, unsupported, failed }

/// Schedules a repeating daily "time to study" notification.
///
/// Supported on Android and iOS. On other platforms (web, desktop) the
/// settings are still saved but [isSupported] is false and nothing is shown.
class NotificationService extends ChangeNotifier {
  static const String _enabledKey = 'pypath_reminder_enabled';
  static const String _hourKey = 'pypath_reminder_hour';
  static const String _minuteKey = 'pypath_reminder_minute';

  static const int _reminderId = 1001;
  static const String _channelId = 'pypath_daily_reminder';
  static const String _channelName = 'Daily study reminder';

  static const List<String> _messages = [
    'Bas 15 minute aaj bhi! Your next PyPath topic is waiting 🐍',
    'Keep your streak alive 🔥 — one topic today?',
    'Future AI Engineer, time to level up! 🚀',
    'Consistency beats intensity. Open PyPath for a quick lesson 📚',
    'Aaj ka quiz try karo — small steps, big results 💪',
  ];

  final FlutterLocalNotificationsPlugin _plugin;

  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  bool _enabled = false;
  TimeOfDay _time = const TimeOfDay(hour: 20, minute: 0);
  bool _pluginReady = false;

  bool get enabled => _enabled;
  TimeOfDay get time => _time;

  /// Daily scheduled notifications work on Android and iOS only.
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Loads saved settings and (re)schedules the reminder if it is enabled.
  /// Never throws — a notification problem must not stop the app starting.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _enabled = prefs.getBool(_enabledKey) ?? false;
    _time = TimeOfDay(
      hour: prefs.getInt(_hourKey) ?? 20,
      minute: prefs.getInt(_minuteKey) ?? 0,
    );

    if (isSupported) {
      try {
        await _ensurePlugin();
        if (_enabled) await _schedule();
      } catch (e) {
        debugPrint('NotificationService init failed: $e');
      }
    }
    notifyListeners();
  }

  /// Turns the reminder on at [time] (asks for permission if needed).
  Future<ReminderResult> enable(TimeOfDay time) async {
    _time = time;
    if (!isSupported) {
      await _persist(enabled: false);
      return ReminderResult.unsupported;
    }
    try {
      await _ensurePlugin();
      final granted = await _requestPermission();
      if (!granted) {
        _enabled = false;
        await _persist(enabled: false);
        notifyListeners();
        return ReminderResult.permissionDenied;
      }
      await _schedule();
      _enabled = true;
      await _persist(enabled: true);
      notifyListeners();
      return ReminderResult.scheduled;
    } catch (e) {
      debugPrint('Failed to schedule reminder: $e');
      _enabled = false;
      await _persist(enabled: false);
      notifyListeners();
      return ReminderResult.failed;
    }
  }

  /// Turns the reminder off and cancels any pending notification.
  Future<void> disable() async {
    _enabled = false;
    await _persist(enabled: false);
    if (isSupported) {
      try {
        await _ensurePlugin();
        await _plugin.cancel(id: _reminderId);
      } catch (e) {
        debugPrint('Failed to cancel reminder: $e');
      }
    }
    notifyListeners();
  }

  /// "8:00 PM" style label.
  String get timeLabel {
    final hour12 = _time.hourOfPeriod == 0 ? 12 : _time.hourOfPeriod;
    final minute = _time.minute.toString().padLeft(2, '0');
    final period = _time.period.name.toUpperCase();
    return '$hour12:$minute $period';
  }

  // ---------------------------------------------------------------------------

  Future<void> _ensurePlugin() async {
    if (_pluginReady) return;
    tz_data.initializeTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_stat_pypath'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
    _pluginReady = true;
  }

  Future<bool> _requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      // Android 13+ shows a system dialog; older versions return true.
      return await android?.requestNotificationsPermission() ?? true;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }

  /// Schedules a notification that repeats every day at [_time].
  ///
  /// The local wall-clock time is converted to UTC, and the notification
  /// repeats on the matching UTC time each day — this avoids needing the
  /// device's IANA time-zone name. (In regions with daylight saving the
  /// reminder can shift by an hour until it is re-saved.)
  Future<void> _schedule() async {
    await _plugin.cancel(id: _reminderId);

    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, _time.hour, _time.minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    final scheduled = tz.TZDateTime.from(next.toUtc(), tz.UTC);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription:
            'A gentle daily nudge to keep your learning streak.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      id: _reminderId,
      scheduledDate: scheduled,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: 'PyPath — time to learn!',
      body: _messages[Random().nextInt(_messages.length)],
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _persist({required bool enabled}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    await prefs.setInt(_hourKey, _time.hour);
    await prefs.setInt(_minuteKey, _time.minute);
  }
}
