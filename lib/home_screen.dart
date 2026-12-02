import 'package:flutter/material.dart';
import 'package:my_app/pages/home_page.dart';
import 'package:my_app/pages/itemList_page.dart';
import 'package:my_app/pages/settings_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  //管理する持ち物リスト.
  final List<Map<String, dynamic>> items = [];

  @override
  Widget build(BuildContext context) {
    // 各タブの画面
    final List<Widget> pages = [
      HomePage(),
      ItemListPage(
        items: items,
        onChanged: () {
          setState(() {
            // リストが変更されたときの処理
          });
        },
      ),
      const SettingsPage(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),

      // 下部のタブメニュー
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: const Color(0xFF66846C),
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'ホーム'),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist_rounded),
            label: 'リスト',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: '設定',
          ),
        ],
      ),
    );
  }
}
