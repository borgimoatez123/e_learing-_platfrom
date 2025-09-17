import 'package:intl/intl.dart';

class Homework {
  final String title;
  final String subject;
  final DateTime dueDate;
 bool isChecked;

  Homework({
    required this.title,
    required this.subject,
    required this.dueDate,
    this.isChecked = false,
  });

  String get dueDateString => DateFormat('dd MMM yyyy').format(dueDate);
}