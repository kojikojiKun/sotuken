
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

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

          const Text(
            'アラーム音量',
            style: TextStyle(fontSize: 20),
          ),

          const SizedBox(height: 10),

          // 音量アイコンと数値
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

          // 音量調整スライダー
          SizedBox(
            width: 280,
            child: Slider(
              value: alarmVolume,
              min: 0,
              max: 100,
              divisions: 100,
              activeColor: const Color(0xFF66846C),
              onChanged: (value) {
                setState(() {
                  alarmVolume = value;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}
