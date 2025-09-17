import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import '../../controllers/notice_board_controller.dart';
import '../../models/notice_board.dart';
import 'package:intl/intl.dart';

class NoticeBoardCalendar extends StatefulWidget {
  const NoticeBoardCalendar({super.key});

  @override
  State<NoticeBoardCalendar> createState() => _NoticeBoardCalendarState();
}

class _NoticeBoardCalendarState extends State<NoticeBoardCalendar> {
  final NoticeBoardController _noticeBoardController = NoticeBoardController();
  List<NoticeBoard> _notices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotices();
  }

  Future<void> _loadNotices() async {
    try {
      print('=== DEBUG: Loading notices in NoticeBoardCalendar ===');
      final notices = await _noticeBoardController.getAllNotices();
      print('DEBUG: Loaded ${notices.length} notices in NoticeBoardCalendar');

      for (int i = 0; i < notices.length; i++) {
        print('DEBUG: Notice $i: ${notices[i].title} - ${notices[i].date}');
      }

      setState(() {
        _notices = notices;
        _isLoading = false;
      });
    } catch (e) {
      print('ERROR: Failed to load notices in NoticeBoardCalendar: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Loading notices...'),
          ],
        ),
      );
    }

    if (_notices.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No notices available',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            Text(
              'Check back later for updates',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    print('DEBUG: Building calendar with ${_notices.length} notices');

    return SfCalendar(
      view: CalendarView.month,
      dataSource: NoticeBoardDataSource(_notices),
      monthViewSettings: const MonthViewSettings(
        appointmentDisplayMode: MonthAppointmentDisplayMode.appointment,
      ),
      appointmentBuilder: (context, details) {
        final NoticeBoard notice = details.appointments.first;
        return Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            notice.title,
            style: const TextStyle(fontSize: 12, color: Colors.black),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}

class NoticeBoardDataSource extends CalendarDataSource {
  NoticeBoardDataSource(List<NoticeBoard> notices) {
    print(
      'DEBUG: Creating calendar data source with ${notices.length} notices',
    );
    appointments = notices;
  }

  @override
  DateTime getStartTime(int index) {
    final notice = appointments![index] as NoticeBoard;
    try {
      final dateTime = DateFormat('dd MMMM yyyy').parse(notice.date);
      print(
        'DEBUG: Parsed date for "${notice.title}": ${notice.date} -> $dateTime',
      );
      return dateTime;
    } catch (e) {
      print(
        'ERROR: Failed to parse date "${notice.date}" for notice "${notice.title}": $e',
      );
      return DateTime.now();
    }
  }

  @override
  DateTime getEndTime(int index) {
    final notice = appointments![index] as NoticeBoard;
    try {
      return DateFormat(
        'dd MMMM yyyy',
      ).parse(notice.date).add(const Duration(hours: 1));
    } catch (e) {
      return DateTime.now().add(const Duration(hours: 1));
    }
  }

  @override
  String getSubject(int index) {
    final notice = appointments![index] as NoticeBoard;
    return notice.title;
  }

  @override
  Color getColor(int index) {
    return Colors.deepPurple.shade100;
  }
}
