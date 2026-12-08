
import 'package:flutter/material.dart';
import 'package:my_app/notification_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  // 通知設定
  bool notificationEnabled = true;

  // 音量設定
  bool volumeEnabled = true;

  // アラーム音量
  double alarmVolume = 50;

  // 通知する時間（初期値7:30）
  TimeOfDay selectedTime = const TimeOfDay(
    hour: 7,
    minute: 30,
  );

  // 繰り返し設定
  bool repeatDaily = false;

  // 通知予約状態
  bool isScheduled = false;

  // 通知ON/OFF
  Future<void> changeNotification(bool value) async {

    if (value) {
      final granted =
          await NotificationService.requestPermission();

      if (!mounted) return;

      if (!granted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('通知が許可されていません'),
          ),
        );
        return;
      }

      setState(() {
        notificationEnabled = true;
      });

    } else {
      await NotificationService.cancelNotifications();

      if (!mounted) return;

      setState(() {
        notificationEnabled = false;
        isScheduled = false;
      });
    }
  }

  // 時刻選択
  Future<void> selectNotificationTime() async {

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (pickedTime != null) {
      setState(() {
        selectedTime = pickedTime;
      });
    }
  }

  // 通知予約
  Future<void> setNotification() async {

    if (!notificationEnabled) return;

    try {
      await NotificationService.scheduleNotification(
        time: selectedTime,
        repeatDaily: repeatDaily,
      );

      if (!mounted) return;

      setState(() {
        isScheduled = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            repeatDaily
                ? '毎日 ${selectedTime.format(context)} に通知します'
                : '${selectedTime.format(context)} に通知を予約しました',
          ),
        ),
      );

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('通知の予約に失敗しました: $e'),
        ),
      );
    }
  }

  // 通知予約キャンセル
  Future<void> cancelNotification() async {

    await NotificationService.cancelScheduledNotification();

    if (!mounted) return;

    setState(() {
      isScheduled = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('通知予約をキャンセルしました'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Icon(
              Icons.settings,
              size: 60,
              color: Color(0xFF66846C),
            ),

            const SizedBox(height: 16),

            const Text(
              '設定画面',
              style: TextStyle(fontSize: 24),
            ),

            const SizedBox(height: 30),

            // 通知設定
            SwitchListTile(
              title: const Text('通知設定'),
              subtitle: const Text('通知のON/OFF'),
              secondary: const Icon(Icons.notifications),
              value: notificationEnabled,
              activeColor: const Color(0xFF66846C),
              onChanged: changeNotification,
            ),

            const Divider(),

            // 通知時間設定
            const Text(
              '通知時間設定',
              style: TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 10),

            // 時刻表示
            Text(
              selectedTime.format(context),
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: Color(0xFF66846C),
              ),
            ),

            const SizedBox(height: 10),

            // 時刻選択ボタン
            ElevatedButton.icon(
              onPressed: notificationEnabled
                  ? selectNotificationTime
                  : null,
              icon: const Icon(Icons.access_time),
              label: const Text('時間を設定する'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF66846C),
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 25),

            // 繰り返し設定
            const Text(
              '繰り返し設定',
              style: TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 10),

            SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: false,
                  label: Text('1回だけ'),
                  icon: Icon(Icons.looks_one),
                ),
                ButtonSegment<bool>(
                  value: true,
                  label: Text('毎日'),
                  icon: Icon(Icons.repeat),
                ),
              ],
              selected: {repeatDaily},
              onSelectionChanged: notificationEnabled
                  ? (value) {
                      setState(() {
                        repeatDaily = value.first;
                      });
                    }
                  : null,
            ),

            const SizedBox(height: 25),

            // 通知予約ボタン
            ElevatedButton.icon(
              onPressed: notificationEnabled
                  ? setNotification
                  : null,
              icon: const Icon(Icons.notifications_active),
              label: const Text('通知を予約する'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF66846C),
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 10),

            // 予約キャンセル
            OutlinedButton.icon(
              onPressed: isScheduled
                  ? cancelNotification
                  : null,
              icon: const Icon(Icons.cancel),
              label: const Text('予約をキャンセル'),
            ),

            const SizedBox(height: 10),

            if (isScheduled)
              const Text(
                '通知が予約されています',
                style: TextStyle(
                  color: Color(0xFF66846C),
                  fontWeight: FontWeight.bold,
                ),
              ),

            const SizedBox(height: 30),

            const Divider(),

            // 音量設定
            SwitchListTile(
              title: const Text('音量設定'),
              subtitle: const Text('アラーム音量調整のON/OFF'),
              secondary: const Icon(Icons.volume_up),
              value: volumeEnabled,
              activeColor: const Color(0xFF66846C),
              onChanged: (value) {
                setState(() {
                  volumeEnabled = value;
                });
              },
            ),

            const SizedBox(height: 20),

            // 音量調整
            Opacity(
              opacity: volumeEnabled ? 1.0 : 0.4,
              child: Column(
                children: [

                  const Text(
                    'アラーム音量',
                    style: TextStyle(fontSize: 20),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      const Icon(Icons.volume_down),

                      Text(
                        '${alarmVolume.toInt()}%',
                        style: const TextStyle(fontSize: 18),
                      ),

                      const Icon(Icons.volume_up),

                    ],
                  ),

                  SizedBox(
                    width: 280,
                    child: Slider(
                      value: alarmVolume,
                      min: 0,
                      max: 100,
                      divisions: 100,
                      activeColor: const Color(0xFF66846C),
                      onChanged: volumeEnabled
                          ? (value) {
                              setState(() {
                                alarmVolume = value;
                              });
                            }
                          : null,
                    ),
                  ),

                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
