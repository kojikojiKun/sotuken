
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

  // 音量設定のON/OFF
  bool volumeEnabled = true;

  // アラーム音量（初期値50%）
  double alarmVolume = 50;

  // 通知設定の変更
  Future<void> changeNotification(bool value) async {

    if (value) {
      // 通知許可をリクエスト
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
      // 通知を停止
      await NotificationService.cancelNotifications();

      if (!mounted) return;

      setState(() {
        notificationEnabled = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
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

          const SizedBox(height: 40),

          // 通知設定
          SwitchListTile(
            title: const Text('通知設定'),
            subtitle: const Text('通知のON/OFF'),
            secondary: const Icon(Icons.notifications),
            value: notificationEnabled,
            activeThumbColor: const Color(0xFF66846C),
            onChanged: changeNotification,
          ),

          const Divider(),

          // 音量設定ON/OFF
          SwitchListTile(
            title: const Text('音量設定'),
            subtitle: const Text('アラーム音量調整のON/OFF'),
            secondary: const Icon(Icons.volume_up),
            value: volumeEnabled,
            activeThumbColor: const Color(0xFF66846C),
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

          const SizedBox(height: 30),

          // 通知テストボタン
          ElevatedButton.icon(
            onPressed: notificationEnabled
                ? () async {
                    await NotificationService.showNotification();
                  }
                : null,
            icon: const Icon(Icons.notifications_active),
            label: const Text('通知テスト'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF66846C),
              foregroundColor: Colors.white,
            ),
          ),

        ],
      ),
    );
  }
}
