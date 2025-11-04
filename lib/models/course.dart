import 'dart:convert';

enum CourseLevel {
  beginner,
  intermediate,
  advanced,
  expert,
}

extension CourseLevelExtension on CourseLevel {
  String get displayName {
    switch (this) {
      case CourseLevel.beginner:
        return 'Beginner';
      case CourseLevel.intermediate:
        return 'Intermediate';
      case CourseLevel.advanced:
        return 'Advanced';
      case CourseLevel.expert:
        return 'Expert';
    }
  }

  static CourseLevel fromString(String value) {
    final v = value.toLowerCase();
    switch (v) {
      case 'beginner':
        return CourseLevel.beginner;
      case 'intermediate':
        return CourseLevel.intermediate;
      case 'advanced':
        return CourseLevel.advanced;
      case 'expert':
        return CourseLevel.expert;
      default:
        return CourseLevel.beginner;
    }
  }
}

class Course {
  final int id;
  final int categoryId;
  final String name;
  final String description;
  final String duration; // e.g. "10 hours"
  final CourseLevel level;
  final double price;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Course({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.duration,
    required this.level,
    required this.price,
    this.createdAt,
    this.updatedAt,
  });

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] is int
          ? map['id']
          : int.tryParse(map['id'].toString()) ?? 0,
      categoryId: map['category_id'] is int
          ? map['category_id']
          : int.tryParse(map['category_id'].toString()) ?? 0,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      duration: map['duration'] ?? '',
      level: map['level'] != null
          ? CourseLevelExtension.fromString(map['level'])
          : CourseLevel.beginner,
      price: (map['price'] ?? 0).toDouble(),
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'duration': duration,
      'level': level.displayName,
      'price': price,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  String toJson() => json.encode(toMap());

  factory Course.fromJson(String source) => Course.fromMap(json.decode(source));
}
