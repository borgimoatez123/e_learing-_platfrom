enum NoticeBoardType { quiz, vacation, exam, course }

class NoticeBoard {
  final String title;
  final String date;
  final String? description;
  final NoticeBoardType type;
  final List<String> classIds; // Add this field

  NoticeBoard({
    required this.title,
    required this.date,
    this.description,
    required this.type,
    required this.classIds, // Add this parameter
  });

  // Factory constructor to create NoticeBoard from JSON
  factory NoticeBoard.fromJson(Map<String, dynamic> json) {
    return NoticeBoard(
      title: json['title'] ?? '',
      date: _formatDate(json['date'] ?? ''),
      description: json['description'],
      type: _stringToNoticeBoardType(json['type'] ?? 'course'),
      classIds: List<String>.from(
        json['class_ids'] ?? [],
      ), // Handle class_ids array
    );
  }

  // Convert NoticeBoard to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'date': date,
      'description': description,
      'type': _noticeBoardTypeToString(type),
      'class_ids': classIds, // Include class_ids in JSON
    };
  }

  // Helper method to convert string to NoticeBoardType
  static NoticeBoardType _stringToNoticeBoardType(String typeString) {
    switch (typeString.toLowerCase()) {
      case 'quiz':
        return NoticeBoardType.quiz;
      case 'vacation':
        return NoticeBoardType.vacation;
      case 'exam':
        return NoticeBoardType.exam;
      case 'course':
        return NoticeBoardType.course;
      default:
        return NoticeBoardType.course;
    }
  }

  // Helper method to convert NoticeBoardType to string
  static String _noticeBoardTypeToString(NoticeBoardType type) {
    switch (type) {
      case NoticeBoardType.quiz:
        return 'quiz';
      case NoticeBoardType.vacation:
        return 'vacation';
      case NoticeBoardType.exam:
        return 'exam';
      case NoticeBoardType.course:
        return 'course';
    }
  }

  // Helper method to format ISO date to readable format
  static String _formatDate(String isoDate) {
    try {
      final DateTime dateTime = DateTime.parse(isoDate);
      final List<String> months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December',
      ];
      return '${dateTime.day.toString().padLeft(2, '0')} ${months[dateTime.month - 1]} ${dateTime.year}';
    } catch (e) {
      return isoDate; // Return original if parsing fails
    }
  }
}
