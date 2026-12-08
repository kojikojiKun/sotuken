
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class ItemList extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final Function(int) onDelete;
  final VoidCallback onChanged;

  const ItemList({
    super.key,
    required this.items,
    required this.onDelete,
    required this.onChanged,
  });

  // 写真を選択
  Future<void> selectPhoto(
    BuildContext context,
    int index,
    ImageSource source,
  ) async {
    final picker = ImagePicker();

    try {
      final XFile? pickedFile = await picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      // アプリ内に写真を保存
      final directory = await getApplicationDocumentsDirectory();

      final extension = pickedFile.path.contains('.')
          ? pickedFile.path.split('.').last
          : 'jpg';

      final newPath =
          '${directory.path}/item_${DateTime.now().microsecondsSinceEpoch}.$extension';

      final savedFile = await File(pickedFile.path).copy(newPath);

      // 古い写真があれば削除
      final oldPath = items[index]['imagePath']?.toString() ?? '';

      if (oldPath.isNotEmpty) {
        final oldFile = File(oldPath);

        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      }

      // 写真の保存先を登録
      items[index]['imagePath'] = savedFile.path;

      onChanged();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('写真の追加に失敗しました: $e')),
        );
      }
    }
  }

  // 写真を削除
  Future<void> deletePhoto(int index) async {
    final path = items[index]['imagePath']?.toString() ?? '';

    if (path.isNotEmpty) {
      final file = File(path);

      if (await file.exists()) {
        await file.delete();
      }
    }

    items[index]['imagePath'] = '';
    onChanged();
  }

  // 写真を拡大表示
  void showPhoto(BuildContext context, String path) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: InteractiveViewer(
            child: Image.file(File(path)),
          ),
        );
      },
    );
  }

  // 写真のメニュー
  void showPhotoMenu(BuildContext context, int index) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('カメラで撮影'),
                onTap: () {
                  Navigator.pop(context);
                  selectPhoto(context, index, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('アルバムから選択'),
                onTap: () {
                  Navigator.pop(context);
                  selectPhoto(context, index, ImageSource.gallery);
                },
              ),
              if ((items[index]['imagePath'] ?? '').toString().isNotEmpty)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                  title: const Text('写真を削除'),
                  onTap: () {
                    Navigator.pop(context);
                    deletePhoto(index);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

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
        final imagePath =
            items[index]['imagePath']?.toString() ?? '';

        final hasPhoto = imagePath.isNotEmpty &&
            File(imagePath).existsSync();

        return Card(
          child: ListTile(
            leading: GestureDetector(
              onTap: hasPhoto
                  ? () => showPhoto(context, imagePath)
                  : null,
              child: Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0EB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: hasPhoto
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(imagePath),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const Icon(
                        Icons.shopping_bag_outlined,
                        color: Color(0xFF66846C),
                      ),
              ),
            ),

            title: Text(
              items[index]['name'].toString(),
            ),

            subtitle: Text(
              hasPhoto ? '写真を添付済み' : '写真なし',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.add_a_photo_outlined,
                    color: Color(0xFF66846C),
                  ),
                  onPressed: () => showPhotoMenu(context, index),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.grey,
                  ),
                  onPressed: () => onDelete(index),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
