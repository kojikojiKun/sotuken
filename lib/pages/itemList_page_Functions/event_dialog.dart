
import 'package:flutter/material.dart';

// 予定追加・編集を呼び出すクラス
class EventDialog {

  static Future<Map<String, dynamic>?> show({
    required BuildContext context,
    Map<String, dynamic>? event,
  }) {

    return showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return _EventDialogForm(event: event);
      },
    );
  }
}

// 予定入力画面
class _EventDialogForm extends StatefulWidget {

  final Map<String, dynamic>? event;

  const _EventDialogForm({
    this.event,
  });

  @override
  State<_EventDialogForm> createState() =>
      _EventDialogFormState();
}

class _EventDialogFormState extends State<_EventDialogForm> {

  late TextEditingController titleController;
  late TextEditingController memoController;

  TimeOfDay selectedTime = const TimeOfDay(
    hour: 9,
    minute: 0,
  );

  @override
  void initState() {
    super.initState();

    // コントローラーを画面の初期化時に作成
    titleController = TextEditingController(
      text: widget.event?['title'] ?? '',
    );

    memoController = TextEditingController(
      text: widget.event?['memo'] ?? '',
    );

    // 編集時は登録済みの時間を設定
    if (widget.event != null) {

      final time = widget.event!['time'] ?? '';

      if (time.toString().contains(':')) {

        final parts = time.split(':');

        selectedTime = TimeOfDay(
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        );
      }
    }
  }

  // 時間を文字列に変換
  String formatTime(TimeOfDay time) {

    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }

  // 時間選択
  Future<void> selectTime() async {

    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (!mounted || picked == null) return;

    setState(() {
      selectedTime = picked;
    });
  }

  // 保存
  void saveEvent() {

    final title = titleController.text.trim();

    if (title.isEmpty) return;

    Navigator.pop(context, {

      'title': title,

      'time': formatTime(selectedTime),

      'memo': memoController.text.trim(),

    });
  }

  @override
  void dispose() {

    // 画面が破棄されるタイミングで解放
    titleController.dispose();
    memoController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return AlertDialog(

      title: Text(
        widget.event == null ? '予定を追加' : '予定を編集',
      ),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // 予定名
            TextField(
              controller: titleController,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                labelText: '予定名',
                hintText: '例：旅行、学校、仕事',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // 時間
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(

                onPressed: selectTime,

                icon: const Icon(Icons.access_time),

                label: Text(
                  formatTime(selectedTime),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // メモ
            TextField(
              controller: memoController,
              keyboardType: TextInputType.multiline,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'メモ',
                hintText: '予定についてのメモ',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),

      actions: [

        // キャンセル
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('キャンセル'),
        ),

        // 保存
        ElevatedButton(
          onPressed: saveEvent,

          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF66846C),
            foregroundColor: Colors.white,
          ),

          child: const Text('保存'),
        ),
      ],
    );
  }
}
