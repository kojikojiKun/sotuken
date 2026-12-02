import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Color mainColor = const Color(0xFF8056E8);

  @override
  Widget build(BuildContext context) {
    int checkedCount = checklistItems.where((item) => item.isChecked).length;

    double progress = checklistItems.isEmpty
        ? 0
        : checkedCount / checklistItems.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3FF),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // タイトル
              const Text(
                'おでかけ準備リスト',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF292044),
                ),
              ),

              const SizedBox(height: 20),

              // 日付カード
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_month, color: mainColor, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        '12月20日(土)  東京ディズニー旅行',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 天気カード
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.wb_sunny, color: Colors.orange, size: 40),
                    const SizedBox(width: 15),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '12°C / 5°C',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '最高 15°C・最低 6°C',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.checkroom, color: mainColor, size: 30),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // 必要なものタイトル
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '必要なもの',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '$checkedCount / ${checklistItems.length}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 進捗バー
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: const Color(0xFFE3D9FA),
                  valueColor: AlwaysStoppedAnimation<Color>(mainColor),
                ),
              ),

              const SizedBox(height: 16),

              // チェックリスト
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),

                child: Column(
                  children: checklistItems.map((item) {
                    return CheckboxListTile(
                      value: item.isChecked,

                      activeColor: mainColor,

                      title: Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      secondary: const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                      ),

                      controlAffinity: ListTileControlAffinity.leading,

                      onChanged: (value) {
                        setState(() {
                          item.isChecked = value ?? false;
                        });
                      },
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 24),

              // 完了ボタン
              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      for (var item in checklistItems) {
                        item.isChecked = true;
                      }
                    });
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: mainColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 3,
                  ),

                  child: const Text(
                    'すべてチェックして完了',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // 忘れ物確認メッセージ
              Center(
                child: Text(
                  checkedCount == checklistItems.length
                      ? '🎉 準備完了！忘れ物はありません！'
                      : '忘れ物がないか確認しましょう！',
                  style: TextStyle(
                    color: mainColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChecklistItem {
  String name;
  bool isChecked;

  ChecklistItem({required this.name, this.isChecked = false});
}

// 持ち物リストの共通データ
final List<ChecklistItem> checklistItems = [
  ChecklistItem(name: 'チケット・財布', isChecked: true),
  ChecklistItem(name: 'スマホ・充電器', isChecked: true),
  ChecklistItem(name: '着替え'),
  ChecklistItem(name: 'メイク道具'),
  ChecklistItem(name: 'モバイルバッテリー'),
];
