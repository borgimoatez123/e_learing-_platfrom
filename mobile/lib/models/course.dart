class Course {
  final String id;
  final String title;
  final String description;
  final String subjectId;
  final Teacher? teacher;
  final ClassInfo? classInfo;
  final List<CourseResource> resources;
  final DateTime? createdAt;
  final bool isOnline;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.subjectId,
    this.teacher,
    this.classInfo,
    required this.resources,
    this.createdAt,
    required this.isOnline,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      subjectId: json['subject_id'] ?? '', // Changed from 'subjectId' to 'subject_id'
      teacher: json['teacher_id'] != null // Changed from 'teacher' to 'teacher_id'
          ? Teacher.fromJson(json['teacher_id'])
          : null,
      classInfo: json['class_id'] != null // Changed from 'classInfo' to 'class_id'
          ? ClassInfo.fromJson(json['class_id'])
          : null,
      resources: (json['resources'] as List<dynamic>? ?? [])
          .map((resource) => CourseResource.fromJson(resource))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      isOnline: json['is_online'] ?? false, // Changed from 'isOnline' to 'is_online'
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'subject_id': subjectId, // Changed from 'subjectId' to 'subject_id'
      'teacher_id': teacher?.toJson(), // Changed from 'teacher' to 'teacher_id'
      'class_id': classInfo?.toJson(), // Changed from 'classInfo' to 'class_id'
      'resources': resources.map((resource) => resource.toJson()).toList(),
      'createdAt': createdAt?.toIso8601String(),
      'is_online': isOnline, // Changed from 'isOnline' to 'is_online'
    };
  }
}

class Teacher {
  final String id;
  final String name;
  final String email;

  Teacher({required this.id, required this.name, required this.email});

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name, 'email': email};
  }
}

class ClassInfo {
  final String id;
  final String name;

  ClassInfo({required this.id, required this.name});

  factory ClassInfo.fromJson(Map<String, dynamic> json) {
    return ClassInfo(id: json['_id'] ?? '', name: json['name'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'name': name};
  }
}

class CourseResource {
  final String type;
  final String url;
  final String title;
  final String description;

  CourseResource({
    required this.type,
    required this.url,
    required this.title,
    required this.description,
  });

  factory CourseResource.fromJson(Map<String, dynamic> json) {
    return CourseResource(
      type: json['type'] ?? '',
      url: json['url'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'url': url,
      'title': title,
      'description': description,
    };
  }
}
