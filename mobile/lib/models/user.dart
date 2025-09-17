class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? educationCode;
  final String? classId;
  final List<String>? classIds;
  final List<String>? subjects;
  final Profile? profile;
  final bool isApproved;
  final String? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.educationCode,
    this.classId,
    this.classIds,
    this.subjects,
    this.profile,
    required this.isApproved,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'student',
      educationCode: json['education_code'],
      classId: _extractObjectId(json['class_id']),
      classIds: json['class_ids'] != null
          ? List<String>.from(json['class_ids'].map((x) => _extractObjectId(x)))
          : null,
      subjects: json['subjects'] != null
          ? List<String>.from(json['subjects'])
          : null,
      profile: json['profile'] != null
          ? Profile.fromJson(json['profile'])
          : null,
      isApproved: json['is_approved'] ?? false,
      createdAt: json['createdAt'],
    );
  }

  // Helper method to extract ObjectId from MongoDB format
  static String? _extractObjectId(dynamic value) {
    if (value == null) return null;

    // If it's already a string, return it
    if (value is String) return value;

    // If it's a MongoDB ObjectId format {"$oid": "..."}
    if (value is Map<String, dynamic> && value.containsKey('\$oid')) {
      return value['\$oid'];
    }

    // Fallback to toString()
    return value.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'role': role,
      'education_code': educationCode,
      'class_id': classId,
      'class_ids': classIds,
      'subjects': subjects,
      'profile': profile?.toJson(),
      'is_approved': isApproved,
      'createdAt': createdAt,
    };
  }
}

class Profile {
  final String? photoUrl;
  final String? phone;

  Profile({this.photoUrl, this.phone});

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(photoUrl: json['photo_url'], phone: json['phone']);
  }

  Map<String, dynamic> toJson() {
    return {'photo_url': photoUrl, 'phone': phone};
  }
}
