
import 'package:flutter/material.dart';

class ItemList extends StatelessWidget {

  final List<Map<String, dynamic>> items;
  final Function(int) onDelete;

  const ItemList({
    super.key,
    required this.items,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {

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
              onPressed: () => onDelete(index),
            ),
          ),
        );
      }),
    );
  }
}
