class ClassModel {
  final String id;
  final String name;
  final List<String>? students;
  final List<String>? teachers;
  final List<Subject>? subjects;
  final String? createdAt;

  ClassModel({
    required this.id,
    required this.name,
    this.students,
    this.teachers,
    this.subjects,
    this.createdAt,
  });

  factory ClassModel.fromJson(Map<String, dynamic> json) {
    return ClassModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      students: json['students'] != null
          ? List<String>.from(json['students'].map((x) => x.toString()))
          : null,
      teachers: json['teachers'] != null
          ? List<String>.from(json['teachers'].map((x) => x.toString()))
          : null,
      subjects: json['subjects'] != null
          ? List<Subject>.from(json['subjects'].map((x) => Subject.fromJson(x)))
          : null,
      createdAt: json['createdAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'students': students,
      'teachers': teachers,
      'subjects': subjects?.map((x) => x.toJson()).toList(),
      'createdAt': createdAt,
    };
  }
}

class Subject {
  final String name;
  final String teacherId;

  Subject({required this.name, required this.teacherId});

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      name: json['name'] ?? '',
      teacherId: json['teacher_id'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'teacher_id': teacherId};
  }
}
