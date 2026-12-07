
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // 通知機能の初期化
  static Future<void> initialize() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(settings: settings);
  }

  // 通知の許可をリクエスト
  static Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    return await android?.requestNotificationsPermission() ?? false;
  }

  // 通知を送信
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

  // 通知をキャンセル
  static Future<void> cancelNotifications() async {
    await _plugin.cancelAll();
  }
}
