import 'package:flutter/material.dart';
import 'package:my_app/pages/itemList_page_Functions/calendar_widget.dart';
import 'package:my_app/pages/itemList_page_Functions/event_dialog.dart';
import 'package:my_app/pages/itemList_page_Functions/event_list.dart';
import 'package:my_app/pages/itemList_page_Functions/item_list.dart';
import 'package:my_app/item_storage.dart';

class ItemListPage extends StatefulWidget {
  // ホーム画面と共有する共通の持ち物
  final List<Map<String, dynamic>> items;

  // データ変更をホーム画面に知らせる
  final VoidCallback onChanged;

  const ItemListPage({super.key, required this.items, required this.onChanged});

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  // 入力欄
  final TextEditingController controller = TextEditingController();

  bool isLoading = true;

  // 選択中の日付
  DateTime _selectedDay = DateTime.now();

  // カレンダーの表示中の日付
  DateTime _focusedDay = DateTime.now();

  // 日付ごとの持ち物
  Map<DateTime, List<Map<String, dynamic>>> dateItems = {};

  // 日付ごとの予定
  Map<DateTime, List<Map<String, dynamic>>> dateEvents = {};

  // 日付の時刻をリセット
  DateTime _dateKey(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // 選択した日の持ち物
  List<Map<String, dynamic>> get selectedItems {
    return dateItems[_dateKey(_selectedDay)] ?? [];
  }

  // 選択した日の予定
  List<Map<String, dynamic>> get selectedEvents {
    return dateEvents[_dateKey(_selectedDay)] ?? [];
  }

  // 保存データを読み込む
  Future<void> loadItems() async {
    final data = await ItemStorage.load();

    if (!mounted) return;

    setState(() {
      widget.items
        ..clear()
        ..addAll(data.commonItems);

      dateItems = data.dateItems;

      isLoading = false;
    });

    widget.onChanged();
  }

  // 共通の持ち物を追加
  void addCommonItem() {
    @override
    void initState() {
      super.initState();
      loadItems();
    }

    // 保存する
    Future<void> saveItems() async {
      await ItemStorage.save(commonItems: widget.items, dateItems: dateItems);
    }

    // 共通の持ち物を追加
    Future<void> addCommonItem() async {
      String name = controller.text.trim();

      if (name.isEmpty) return;

      setState(() {
        widget.items.add({'name': name, 'checked': false, 'imagePath': ''});
      });

      controller.clear();
      widget.onChanged();

      await saveItems();
    }

    // 日付ごとの持ち物を追加
    Future<void> addDateItem() async {
      String name = controller.text.trim();

      if (name.isEmpty) return;

      setState(() {
        DateTime key = _dateKey(_selectedDay);

        dateItems.putIfAbsent(key, () => []);

        dateItems[key]!.add({'name': name, 'checked': false, 'imagePath': ''});
      });

      controller.clear();
      widget.onChanged();
    }

    Future<void> deleteDateItem(int index) async {
      setState(() {
        DateTime key = _dateKey(_selectedDay);

        dateItems[key]!.removeAt(index);

        if (dateItems[key]!.isEmpty) {
          dateItems.remove(key);
        }
      });

      widget.onChanged();

      await saveItems();
    }

    // 共通の持ち物を削除
    Future<void> deleteCommonItem(int index) async {
      setState(() {
        widget.items.removeAt(index);
      });

      widget.onChanged();

      await saveItems();
    }

    // 予定を追加
    Future<void> addEvent() async {
      final event = await EventDialog.show(context: context);

      if (!mounted || event == null) return;

      setState(() {
        DateTime key = _dateKey(_selectedDay);

        dateEvents.putIfAbsent(key, () => []);

        dateEvents[key]!.add(event);

        // 時間順に並べる
        dateEvents[key]!.sort((a, b) {
          return a['time'].compareTo(b['time']);
        });
      });
    }

    // 予定を編集
    Future<void> editEvent(int index) async {
      final oldEvent = selectedEvents[index];

      final event = await EventDialog.show(context: context, event: oldEvent);

      if (!mounted || event == null) return;

      setState(() {
        selectedEvents[index] = event;

        selectedEvents.sort((a, b) {
          return a['time'].compareTo(b['time']);
        });
      });
    }

    // 予定を削除
    void deleteEvent(int index) {
      setState(() {
        DateTime key = _dateKey(_selectedDay);

        dateEvents[key]!.removeAt(index);

        if (dateEvents[key]!.isEmpty) {
          dateEvents.remove(key);
        }
      });
    }

    @override
    void dispose() {
      controller.dispose();
      super.dispose();
    }

    @override
    Widget build(BuildContext context) {
      //ロード画面を表示する.
      if (isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }

      return Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              // タイトル
              const Icon(Icons.checklist, size: 45, color: Color(0xFF66846C)),

              const SizedBox(height: 8),

              const Text('持ち物リスト', style: TextStyle(fontSize: 24)),

              const SizedBox(height: 12),

              // カレンダー
              CalendarWidget(
                selectedDay: _selectedDay,
                focusedDay: _focusedDay,

                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },

                // 予定・持ち物がある日に印を表示
                eventLoader: (day) {
                  return [
                    ...(dateItems[_dateKey(day)] ?? []),
                    ...(dateEvents[_dateKey(day)] ?? []),
                  ];
                },
              ),

              const SizedBox(height: 12),

              // 予定追加ボタン
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: addEvent,
                  icon: const Icon(Icons.add),
                  label: const Text('この日に予定を追加'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF66846C),
                    side: const BorderSide(color: Color(0xFF66846C)),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // 持ち物入力欄
              TextField(
                controller: controller,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(
                  hintText: '必要なものを入力してください',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.edit, color: Color(0xFF66846C)),
                ),
              ),

              const SizedBox(height: 8),

              // 持ち物追加ボタン
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: addCommonItem,
                      icon: const Icon(Icons.add),
                      label: const Text('共通に追加'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF66846C),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: addDateItem,
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('この日に追加'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF66846C),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 各一覧
              Expanded(
                child: ListView(
                  children: [
                    // この日の予定
                    const Text(
                      'この日の予定',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    EventList(
                      events: selectedEvents,
                      onEdit: editEvent,
                      onDelete: deleteEvent,
                    ),

                    const SizedBox(height: 20),

                    // 共通の持ち物
                    const Text(
                      '共通の持ち物',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    ItemList(
                      items: widget.items,
                      onDelete: deleteCommonItem,
                      onChanged: () {
                        setState(() {});
                        widget.onChanged();
                      },
                    ),

                    const SizedBox(height: 20),

                    // 選択した日付の持ち物
                    Text(
                      '${_selectedDay.year}年'
                      '${_selectedDay.month}月'
                      '${_selectedDay.day}日の持ち物',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    ItemList(
                      items: selectedItems,
                      onDelete: deleteDateItem,
                      onChanged: () {
                        setState(() {});
                        widget.onChanged();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    throw UnimplementedError();
  }
}
