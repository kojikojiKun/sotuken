
import 'package:flutter/material.dart';

class EventList extends StatelessWidget {

  final List<Map<String, dynamic>> events;
  final Function(int) onEdit;
  final Function(int) onDelete;

  const EventList({
    super.key,
    required this.events,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {

    if (events.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          '予定は登録されていません',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: List.generate(events.length, (index) {

        final event = events[index];

        final memo = (event['memo'] ?? '').toString();

        return Card(
          child: ListTile(

            leading: const Icon(
              Icons.event,
              color: Color(0xFF66846C),
            ),

            title: Text(
              event['title'].toString(),
            ),

            subtitle: Text(
              '${event['time']}$memo'
                  .replaceFirst(memo, memo.isEmpty ? '' : '\n$memo'),
            ),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [

                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Color(0xFF66846C),
                  ),
                  onPressed: () => onEdit(index),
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
