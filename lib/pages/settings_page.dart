import 'package:flutter/material.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.settings, size: 60, color: Color(0xFF66846C)),
          SizedBox(height: 16),
          Text('設定画面', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}
