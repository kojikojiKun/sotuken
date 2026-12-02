
import 'package:flutter/material.dart';

class ItemListPage extends StatefulWidget {

  // ホーム画面と共有する持ち物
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

  // 持ち物を追加する
  void addItem() {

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

  // 持ち物を削除する
  void deleteItem(int index) {

    setState(() {
      widget.items.removeAt(index);
    });

    widget.onChanged();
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
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // タイトル
            const Icon(
              Icons.checklist,
              size: 60,
              color: Color(0xFF66846C),
            ),

            const SizedBox(height: 16),

            const Text(
              '持ち物リスト',
              style: TextStyle(fontSize: 24),
            ),

            const SizedBox(height: 25),

            // 持ち物入力欄
            Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: controller,

                    decoration: const InputDecoration(
                      hintText: '必要なものを入力してください',
                      border: OutlineInputBorder(),
                    ),

                    onSubmitted: (_) => addItem(),
                  ),
                ),

                const SizedBox(width: 8),

                IconButton(
                  onPressed: addItem,

                  icon: const Icon(
                    Icons.add_circle,
                    size: 40,
                    color: Color(0xFF66846C),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 登録した持ち物の一覧
            Expanded(
              child: widget.items.isEmpty

                  ? const Center(
                      child: Text(
                        '必要なものを登録してください',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                    )

                  : ListView.builder(
                      itemCount: widget.items.length,

                      itemBuilder: (context, index) {

                        return Card(
                          child: ListTile(

                            leading: const Icon(
                              Icons.shopping_bag_outlined,
                              color: Color(0xFF66846C),
                            ),

                            title: Text(
                              widget.items[index]['name'],
                            ),

                            // 削除ボタン
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.grey,
                              ),

                              onPressed: () {
                                deleteItem(index);
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
