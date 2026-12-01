import 'package:flutter/material.dart';

class ItemListPage extends StatelessWidget {
  const ItemListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checklist, size: 60, color: Color(0xFF66846C)),
          SizedBox(height: 16),
          Text('持ち物リスト', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}
