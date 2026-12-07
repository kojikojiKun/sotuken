
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class ItemListPage extends StatefulWidget {

  // ホーム画面と共有する共通の持ち物
  final List<Map<String, dynamic>> items;

  // データ変更をホーム画面に知らせる
  final VoidCallback onChanged;

  const ItemListPage({
    super.key,
    required this.items,
    required this.onChanged,
  });

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {

  // 入力欄
  final TextEditingController controller =
      TextEditingController();

  // 選択中の日付
  DateTime _selectedDay = DateTime.now();

  // カレンダーの表示中の日付
  DateTime _focusedDay = DateTime.now();

  // 日付ごとの持ち物
  Map<DateTime, List<Map<String, dynamic>>> dateItems = {};

  // 日付の時刻をリセットして管理する
  DateTime _dateKey(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  // 選択した日の持ち物を取得
  List<Map<String, dynamic>> get selectedItems {
    return dateItems[_dateKey(_selectedDay)] ?? [];
  }

  // 共通の持ち物を追加
  void addCommonItem() {

    String name = controller.text.trim();

    if (name.isEmpty) return;

    setState(() {
      widget.items.add({
        'name': name,
        'checked': false,
      });
    });

    controller.clear();
    widget.onChanged();
  }

  // 日付ごとの持ち物を追加
  void addDateItem() {

    String name = controller.text.trim();

    if (name.isEmpty) return;

    setState(() {
      DateTime key = _dateKey(_selectedDay);

      dateItems.putIfAbsent(key, () => []);

      dateItems[key]!.add({
        'name': name,
        'checked': false,
      });
    });

    controller.clear();
    widget.onChanged();
  }

  // 共通の持ち物を削除
  void deleteCommonItem(int index) {

    setState(() {
      widget.items.removeAt(index);
    });

    widget.onChanged();
  }

  // 日付ごとの持ち物を削除
  void deleteDateItem(int index) {

    setState(() {
      DateTime key = _dateKey(_selectedDay);

      dateItems[key]!.removeAt(index);

      if (dateItems[key]!.isEmpty) {
        dateItems.remove(key);
      }
    });

    widget.onChanged();
  }

  // 持ち物リストを表示する
  Widget buildItemList(
    List<Map<String, dynamic>> items,
    Function(int) onDelete,
  ) {

    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          'まだ登録されていません',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: List.generate(items.length, (index) {

        return Card(
          child: ListTile(

            leading: const Icon(
              Icons.shopping_bag_outlined,
              color: Color(0xFF66846C),
            ),

            title: Text(
              items[index]['name'].toString(),
            ),

            trailing: IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.grey,
              ),
              onPressed: () {
                onDelete(index);
              },
            ),
          ),
        );
      }),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            // タイトル
            const Icon(
              Icons.checklist,
              size: 45,
              color: Color(0xFF66846C),
            ),

            const SizedBox(height: 8),

            const Text(
              '持ち物リスト',
              style: TextStyle(fontSize: 24),
            ),

            const SizedBox(height: 12),

            // カレンダー
            TableCalendar<Map<String, dynamic>>(

              firstDay: DateTime.utc(2020, 1, 1),

              lastDay: DateTime.utc(2035, 12, 31),

              focusedDay: _focusedDay,

              locale: 'ja_JP',

              calendarFormat: CalendarFormat.month,

              rowHeight: 38,

              daysOfWeekHeight: 25,

              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: Color(0xFF66846C),
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: Color(0xFF66846C),
                ),
              ),

              selectedDayPredicate: (day) {
                return isSameDay(_selectedDay, day);
              },

              // 日付をタップしたとき
              onDaySelected: (selectedDay, focusedDay) {

                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },

              // 持ち物が登録されている日を取得
              eventLoader: (day) {
                return dateItems[_dateKey(day)] ?? [];
              },

              calendarStyle: const CalendarStyle(

                todayDecoration: BoxDecoration(
                  color: Color(0xFFB6C9B9),
                  shape: BoxShape.circle,
                ),

                selectedDecoration: BoxDecoration(
                  color: Color(0xFF66846C),
                  shape: BoxShape.circle,
                ),

                markerDecoration: BoxDecoration(
                  color: Color(0xFF66846C),
                  shape: BoxShape.circle,
                ),

                markersMaxCount: 3,
              ),
            ),

            const SizedBox(height: 12),

            // 入力欄
            TextField(
              controller: controller,

              decoration: const InputDecoration(
                hintText: '必要なものを入力してください',
                border: OutlineInputBorder(),
                prefixIcon: Icon(
                  Icons.edit,
                  color: Color(0xFF66846C),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // 追加ボタン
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

            // 持ち物一覧
            Expanded(
              child: ListView(
                children: [

                  // 共通の持ち物
                  const Text(
                    '共通の持ち物',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  buildItemList(
                    widget.items,
                    deleteCommonItem,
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

                  buildItemList(
                    selectedItems,
                    deleteDateItem,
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
