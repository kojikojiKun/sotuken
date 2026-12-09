
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter/material.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // 通知機能の初期化
  static Future<void> initialize() async {
    tz.initializeTimeZones();

    // スマホのタイムゾーンを取得
    final timezoneInfo =
        await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(
      tz.getLocation(timezoneInfo.identifier),
    );

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(settings: settings);
  }

  // 通知の許可
  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    return await android?.requestNotificationsPermission() ?? false;
  }

  // 通知をすぐに送信（テスト用）
  static Future<void> showNotification() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'alarm_channel',
        'アラーム通知',
        channelDescription: 'アラームに関する通知',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    await _plugin.show(
      id: 1,
      title: 'アラーム通知',
      body: '通知機能が正常に動作しています！',
      notificationDetails: details,
    );
  }

  // 時間指定通知
  static Future<void> scheduleNotification({
    required TimeOfDay time,
    required bool repeatDaily,
  }) async {

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    // 通知権限の確認
    final notificationGranted =
        await android?.requestNotificationsPermission() ?? false;

    if (!notificationGranted) {
      throw Exception('通知の許可が必要です');
    }

    // 正確なアラームの権限を確認
    final canSchedule =
        await android?.canScheduleExactNotifications() ?? false;

    if (!canSchedule) {
      await android?.requestExactAlarmsPermission();

      final granted =
          await android?.canScheduleExactNotifications() ?? false;

      if (!granted) {
        throw Exception('正確なアラームの許可が必要です');
      }
    }

    // 現在時刻
    final now = tz.TZDateTime.now(tz.local);

    // 設定した時刻
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // すでに過ぎている場合は翌日にする
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(
        const Duration(days: 1),
      );
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'alarm_channel',
        'アラーム通知',
        channelDescription: 'アラームに関する通知',
        importance: Importance.max,
        priority: Priority.high,
      ),
    );

    // 通知を予約
    await _plugin.zonedSchedule(
      id: 100,
      title: 'アラーム通知',
      body: '設定した時間になりました！',
      scheduledDate: scheduledDate,
      notificationDetails: details,
      androidScheduleMode:
          AndroidScheduleMode.exactAllowWhileIdle,

      // 毎日繰り返す場合
      matchDateTimeComponents: repeatDaily
          ? DateTimeComponents.time
          : null,
    );
  }

  // 予約通知をキャンセル
  static Future<void> cancelScheduledNotification() async {
    await _plugin.cancel(id: 100);
  }

  // すべての通知をキャンセル
  static Future<void> cancelNotifications() async {
    await _plugin.cancelAll();
  }
}
