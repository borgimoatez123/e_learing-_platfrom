class Assignment {
  final String? id;
  final String courseId;
  final String teacherId;
  final String classId;
  final String subjectId;
  final String title;
  final String description;
  final DateTime? dueDate;
  final List<AssignmentResource> resources;
  final List<Map<String, dynamic>> submissions;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? v;

  Assignment({
    this.id,
    required this.courseId,
    required this.teacherId,
    required this.classId,
    required this.subjectId,
    required this.title,
    required this.description,
    this.dueDate,
    this.resources = const [],
    this.submissions = const [],
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: _extractObjectId(json['_id']),
      courseId: _extractObjectId(json['course_id']) ?? '',
      teacherId: _extractObjectId(json['teacher_id']) ?? '',
      classId: _extractObjectId(json['class_id']) ?? '',
      subjectId: _extractObjectId(json['subject_id']) ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      dueDate: _parseDate(json['due_date']),
      resources: (json['resources'] as List<dynamic>? ?? [])
          .map((e) => AssignmentResource.fromJson(e as Map<String, dynamic>))
          .toList(),
      submissions: (json['submissions'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
      v: json['__v'],
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'course_id': courseId,
      'teacher_id': teacherId,
      'class_id': classId,
      'subject_id': subjectId,
      'title': title,
      'description': description,
      'due_date': dueDate?.toIso8601String(),
      'resources': resources.map((e) => e.toJson()).toList(),
      'submissions': submissions,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
    if (id != null) data['_id'] = id;
    if (v != null) data['__v'] = v;
    return data;
  }

  static String? _extractObjectId(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is Map<String, dynamic>) {
      if (value.containsKey('\$oid')) return value['\$oid'] as String?;
      if (value.containsKey('_id')) return value['_id']?.toString();
      if (value.containsKey('id')) return value['id']?.toString();
    }
    return value.toString();
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    if (value is Map<String, dynamic> && value.containsKey('\$date')) {
      final dateVal = value['\$date'];
      if (dateVal is String) return DateTime.tryParse(dateVal);
      if (dateVal is int) {
        // epoch millis
        return DateTime.fromMillisecondsSinceEpoch(dateVal, isUtc: true);
      }
    }
    return null;
  }
}

enum AssignmentResourceType { pdf, text }

class AssignmentResourceTypeHelper {
  static AssignmentResourceType fromString(String? s) {
    switch ((s ?? '').toLowerCase()) {
      case 'pdf':
        return AssignmentResourceType.pdf;
      case 'text':
        return AssignmentResourceType.text;
      default:
        // Default to pdf if unknown to keep it constrained
        return AssignmentResourceType.pdf;
    }
  }

  static String toStringValue(AssignmentResourceType t) {
    switch (t) {
      case AssignmentResourceType.pdf:
        return 'pdf';
      case AssignmentResourceType.text:
        return 'text';
    }
  }
}

class AssignmentResource {
  final String? id;
  final AssignmentResourceType type;
  final String fileUrl;
  final String addedBy;
  final DateTime? addedAt;

  AssignmentResource({
    this.id,
    required this.type,
    required this.fileUrl,
    required this.addedBy,
    this.addedAt,
  });

  factory AssignmentResource.fromJson(Map<String, dynamic> json) {
    return AssignmentResource(
      id: Assignment._extractObjectId(json['_id']),
      type: AssignmentResourceTypeHelper.fromString(json['type']),
      fileUrl: json['file_url'] ?? json['url'] ?? '',
      addedBy: Assignment._extractObjectId(json['added_by']) ?? '',
      addedAt: Assignment._parseDate(json['added_at']),
    );
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'type': AssignmentResourceTypeHelper.toStringValue(type),
      'file_url': fileUrl,
      'added_by': addedBy,
      'added_at': addedAt?.toIso8601String(),
    };
    if (id != null) data['_id'] = id;
    return data;
  }

  bool get isPdf => type == AssignmentResourceType.pdf;
  bool get isText => type == AssignmentResourceType.text;
}
