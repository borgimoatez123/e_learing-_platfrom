import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../controllers/timetable_controller.dart';
import '../../controllers/notice_board_controller.dart';
import '../../models/timetable.dart';
import '../../models/notice_board.dart';
import '../../utils/constants/colors.dart';
import '../commponte/swipeup.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  late TimetableController _timetableController;
  late NoticeBoardController _noticeBoardController;
  List<NoticeBoard> _notices = [];
  bool _noticesLoading = true;

  final List<String> _weekDays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _timetableController = TimetableController();
    _noticeBoardController = NoticeBoardController();
    _loadData();
  }

  @override
  void dispose() {
    _timetableController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    await Future.wait([_loadTimetables(), _loadNotices()]);
  }

  Future<void> _loadTimetables() async {
    await _timetableController.fetchTimetables();
  }

  Future<void> _loadNotices() async {
    try {
      print('=== DEBUG: Loading notices in CalendarScreen ===');
      final notices = await _noticeBoardController.getAllNotices();
      print('DEBUG: Loaded ${notices.length} notices in CalendarScreen');
      setState(() {
        _notices = notices;
        _noticesLoading = false;
      });
    } catch (e) {
      print('ERROR: Failed to load notices in CalendarScreen: $e');
      setState(() {
        _noticesLoading = false;
      });
    }
  }

  String _getDayName(DateTime date) {
    return _weekDays[date.weekday - 1];
  }

  void _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
        _focusedDay = pickedDate;
      });
    }
  }

  void _showSwipeUpMenu() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).bottomSheetTheme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const SwipeUpMenu(),
    );
  }

  // Get notices for a specific date
  List<NoticeBoard> _getNoticesForDate(DateTime date) {
    final target = DateFormat('yyyy-MM-dd').format(date);
    return _notices.where((notice) {
      try {
        // notice.date is normalized to 'yyyy-MM-dd' by the controller
        return notice.date.startsWith(target);
      } catch (e) {
        print('Error matching notice date: ${notice.date}');
        return false;
      }
    }).toList();
  }

  Widget _buildNoticesSection() {
    final selectedDateNotices = _getNoticesForDate(_selectedDate);

    if (selectedDateNotices.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notifications, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Text(
                'Notices for ${DateFormat('MMM dd, yyyy').format(_selectedDate)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...selectedDateNotices
              .map(
                (notice) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _getIconForNoticeType(notice.type),
                            size: 16,
                            color: _getColorForNoticeType(notice.type),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              notice.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (notice.description != null) ...[
                        const SizedBox(height: 4),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            notice.description!,
                            softWrap: false,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              )
              .toList(),
        ],
      ),
    );
  }

  IconData _getIconForNoticeType(NoticeBoardType type) {
    switch (type) {
      case NoticeBoardType.quiz:
        return Icons.quiz;
      case NoticeBoardType.vacation:
        return Icons.beach_access;
      case NoticeBoardType.exam:
        return Icons.assignment;
      case NoticeBoardType.course:
        return Icons.school;
    }
  }

  Color _getColorForNoticeType(NoticeBoardType type) {
    switch (type) {
      case NoticeBoardType.quiz:
        return Colors.orange;
      case NoticeBoardType.vacation:
        return Colors.green;
      case NoticeBoardType.exam:
        return Colors.red;
      case NoticeBoardType.course:
        return Colors.blue;
    }
  }

  Widget _buildTimetableTable(Timetable? timetable) {
    if (timetable == null || timetable.slots.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule_outlined,
              size: 64,
              color: Theme.of(context).disabledColor,
            ),
            const SizedBox(height: 16),
            Text(
              'No classes scheduled',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).disabledColor,
              ),
            ),
            Text(
              'for ${_getDayName(_selectedDate)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).disabledColor,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timetable for ${timetable.day}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: TColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2), // Time
                1: FlexColumnWidth(3), // Subject
                2: FlexColumnWidth(2), // Room
                3: FlexColumnWidth(2), // Teacher
              },
              children: [
                // Header row
                TableRow(
                  decoration: BoxDecoration(
                    color: TColors.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  children: [
                    _buildTableHeader('Time'),
                    _buildTableHeader('Subject'),
                    _buildTableHeader('Room'),
                    _buildTableHeader('Teacher'),
                  ],
                ),
                // Data rows
                ...timetable.slots.asMap().entries.map((entry) {
                  final index = entry.key;
                  final slot = entry.value;
                  final isLastRow = index == timetable.slots.length - 1;

                  return TableRow(
                    decoration: BoxDecoration(
                      color: index % 2 == 0
                          ? Theme.of(context).cardColor
                          : Theme.of(context).cardColor.withOpacity(0.5),
                      borderRadius: isLastRow
                          ? const BorderRadius.only(
                              bottomLeft: Radius.circular(12),
                              bottomRight: Radius.circular(12),
                            )
                          : null,
                    ),
                    children: [
                      _buildTableCell(
                        '${slot.startTime}\n${slot.endTime}',
                        isTime: true,
                      ),
                      _buildTableCell(slot.subject, isSubject: true),
                      _buildTableCell(slot.room),
                      _buildTableCell(slot.teacherId),
                    ],
                  );
                }).toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildTableCell(
    String text, {
    bool isTime = false,
    bool isSubject = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontWeight: isSubject ? FontWeight.w600 : FontWeight.normal,
          fontSize: isTime ? 12 : 14,
        ),
        textAlign: isTime ? TextAlign.center : TextAlign.left,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar', style: TextStyle(color: Colors.white)),
        backgroundColor: TColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadData,
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: _timetableController,
        builder: (context, child) {
          if (_timetableController.isLoading || _noticesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_timetableController.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading data',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _timetableController.errorMessage!,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadData,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Calendar Section
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
                eventLoader: (day) => _getNoticesForDate(day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDate = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                headerStyle: HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  leftChevronIcon: const Icon(
                    Icons.chevron_left,
                    color: Colors.white,
                  ),
                  rightChevronIcon: const Icon(
                    Icons.chevron_right,
                    color: Colors.white,
                  ),
                  decoration: BoxDecoration(
                    color: TColors.primary,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                ),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: TColors.primary.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: TColors.primary,
                    shape: BoxShape.circle,
                  ),
                  defaultTextStyle: Theme.of(context).textTheme.bodyMedium!,
                  markerDecoration: BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Date Picker Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: [
                    Text(
                      'Selected: ${_selectedDate.toLocal().toString().split(' ')[0]} (${_getDayName(_selectedDate)})',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: TColors.primary,
                      ),
                      onPressed: _pickDate,
                      child: const Text('Pick Date'),
                    ),
                  ],
                ),
              ),
              // Notices Section
              _buildNoticesSection(),
              const SizedBox(height: 16),
              // Timetable Table
              Expanded(
                child: _buildTimetableTable(
                  _timetableController.getTimetableForDay(
                    _getDayName(_selectedDate),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showSwipeUpMenu,
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 6,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.keyboard_arrow_up,
          color: Colors.white,
          size: 30,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
