
import 'package:flutter/material.dart';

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
            activeColor: const Color(0xFF66846C),
            onChanged: (value) {
              setState(() {
                notificationEnabled = value;
              });
            },
          ),

          const Divider(),

          // 音量設定ON/OFF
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

        ],
      ),
    );
  }
}
