class TimetableSlot {
  final String startTime;
  final String endTime;
  final String subject;
  final String room;
  final String teacherId;

  TimetableSlot({
    required this.startTime,
    required this.endTime,
    required this.subject,
    required this.room,
    required this.teacherId,
  });

  factory TimetableSlot.fromJson(Map<String, dynamic> json) {
    return TimetableSlot(
      startTime: json['start_time'] ?? '',
      endTime: json['end_time'] ?? '',
      subject: json['subject'] ?? '',
      room: json['room'] ?? '',
      teacherId: json['teacher_id'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start_time': startTime,
      'end_time': endTime,
      'subject': subject,
      'room': room,
      'teacher_id': teacherId,
    };
  }
}

class Timetable {
  final String classId;
  final String day;
  final List<TimetableSlot> slots;

  Timetable({required this.classId, required this.day, required this.slots});

  factory Timetable.fromJson(Map<String, dynamic> json) {
    return Timetable(
      classId: json['class_id'] ?? '',
      day: json['day'] ?? '',
      slots: (json['slots'] as List<dynamic>? ?? [])
          .map((slot) => TimetableSlot.fromJson(slot))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'class_id': classId,
      'day': day,
      'slots': slots.map((slot) => slot.toJson()).toList(),
    };
  }
}
