
import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarWidget extends StatelessWidget {

  final DateTime selectedDay;
  final DateTime focusedDay;

  final Function(DateTime, DateTime) onDaySelected;

  final List<Map<String, dynamic>> Function(DateTime) eventLoader;

  const CalendarWidget({
    super.key,
    required this.selectedDay,
    required this.focusedDay,
    required this.onDaySelected,
    required this.eventLoader,
  });

  @override
  Widget build(BuildContext context) {

    return TableCalendar<Map<String, dynamic>>(

      firstDay: DateTime.utc(2020, 1, 1),
      lastDay: DateTime.utc(2035, 12, 31),

      focusedDay: focusedDay,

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
        return isSameDay(selectedDay, day);
      },

      onDaySelected: onDaySelected,

      eventLoader: eventLoader,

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
    );
  }
}
