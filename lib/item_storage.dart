import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// 読み込んだデータをまとめるクラス
class ItemStorageData {
  final List<Map<String, dynamic>> commonItems;
  final Map<DateTime, List<Map<String, dynamic>>> dateItems;

  ItemStorageData({required this.commonItems, required this.dateItems});
}

class ItemStorage {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  // データを保存
  static Future<void> save({
    required List<Map<String, dynamic>> commonItems,
    required Map<DateTime, List<Map<String, dynamic>>> dateItems,
  }) async {
    // 共通の持ち物
    await _prefs.setString('commonItems', jsonEncode(commonItems));

    // 日付ごとの持ち物
    Map<String, dynamic> saveData = {};

    dateItems.forEach((date, items) {
      String key = '${date.year}-${date.month}-${date.day}';
      saveData[key] = items;
    });

    await _prefs.setString('dateItems', jsonEncode(saveData));
  }

  // データを読み込み
  static Future<ItemStorageData> load() async {
    String? commonData = await _prefs.getString('commonItems');

    String? dateData = await _prefs.getString('dateItems');

    // 共通の持ち物を復元
    List<Map<String, dynamic>> commonItems = [];

    if (commonData != null) {
      commonItems = List<Map<String, dynamic>>.from(
        (jsonDecode(commonData) as List).map(
          (item) => Map<String, dynamic>.from(item),
        ),
      );
    }

    // 日付ごとの持ち物を復元
    Map<DateTime, List<Map<String, dynamic>>> dateItems = {};

    if (dateData != null) {
      Map<String, dynamic> decoded = jsonDecode(dateData);

      decoded.forEach((key, value) {
        List<String> parts = key.split('-');

        DateTime date = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );

        dateItems[date] = List<Map<String, dynamic>>.from(
          (value as List).map((item) => Map<String, dynamic>.from(item)),
        );
      });
    }

    return ItemStorageData(commonItems: commonItems, dateItems: dateItems);
  }
}
