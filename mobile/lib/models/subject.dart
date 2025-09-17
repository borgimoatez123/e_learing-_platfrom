class Subject {
  final String id;
  final String name;
  final String? teacherId;

  Subject({required this.id, required this.name, this.teacherId});

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id:
          _extractObjectId(json['subject_id']) ??
          _extractObjectId(json['_id']) ??
          '',
      name: json['name'] ?? '',
      teacherId: _extractObjectId(json['teacher_id']),
    );
  }

  // Helper method to extract ObjectId from different formats
  static String? _extractObjectId(dynamic value) {
    if (value == null) return null;

    // If it's already a string, return it
    if (value is String) return value;

    // If it's a Map (ObjectId object), extract the string representation
    if (value is Map<String, dynamic>) {
      // Handle MongoDB ObjectId format: {"$oid": "..."}
      if (value.containsKey('\$oid')) {
        return value['\$oid'];
      }
      // Handle nested object with _id or id field
      return value['_id'] ?? value['id'];
    }

    // Fallback to toString()
    return value.toString();
  }

  // Helper method to validate ObjectId format (24-character hex string)
  static bool isValidObjectId(String? id) {
    if (id == null || id.isEmpty) return false;
    return RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(id);
  }

  Map<String, dynamic> toJson() {
    return {'subject_id': id, 'name': name, 'teacher_id': teacherId};
  }
}
