import 'package:my_app/item_storage.dart';

class ItemListController {
  // 共通の持ち物
  final List<Map<String, dynamic>> commonItems = [];

  // 日付ごとの持ち物
  Map<DateTime, List<Map<String, dynamic>>> dateItems = {};

  bool get isLoading => _isLoading;
  bool _isLoading = true;

  // 保存データを読み込む
  Future<void> loadItems() async {
    final data = await ItemStorage.load();

    commonItems
      ..clear()
      ..addAll(data.commonItems);

    dateItems = data.dateItems;

    _isLoading = false;
  }

  // 保存する
  Future<void> saveItems() async {
    await ItemStorage.save(commonItems: commonItems, dateItems: dateItems);
  }

  // 共通の持ち物を追加
  Future<void> addCommonItem(String name) async {
    if (name.trim().isEmpty) return;

    commonItems.add({'name': name.trim(), 'checked': false, 'imagePath': ''});

    await saveItems();
  }

  // 日付ごとの持ち物を追加
  Future<void> addDateItem(DateTime date, String name) async {
    if (name.trim().isEmpty) return;

    final key = _dateKey(date);

    dateItems.putIfAbsent(key, () => []);

    dateItems[key]!.add({
      'name': name.trim(),
      'checked': false,
      'imagePath': '',
    });

    await saveItems();
  }

  // 日付ごとの持ち物を削除
  Future<void> deleteDateItem(DateTime date, int index) async {
    final key = _dateKey(date);

    dateItems[key]!.removeAt(index);

    if (dateItems[key]!.isEmpty) {
      dateItems.remove(key);
    }

    await saveItems();
  }

  // 共通の持ち物を削除
  Future<void> deleteCommonItem(int index) async {
    commonItems.removeAt(index);

    await saveItems();
  }

  // 日付のキーを統一
  DateTime _dateKey(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
