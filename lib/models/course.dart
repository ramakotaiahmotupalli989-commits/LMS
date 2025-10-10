import 'dart:convert';

class Course {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final Map<String, dynamic> fields;
  final String? thumbnailUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? instructorId;
  final List<String> tags;
  final CourseLevel level;
  final int estimatedDuration; // in minutes
  final double rating;
  final int enrollmentCount;

  Course({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    this.fields = const {},
    this.thumbnailUrl,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.instructorId,
    this.tags = const [],
    this.level = CourseLevel.beginner,
    this.estimatedDuration = 0,
    this.rating = 0.0,
    this.enrollmentCount = 0,
  }) : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'fields': fields,
      'thumbnailUrl': thumbnailUrl,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'instructorId': instructorId,
      'tags': tags,
      'level': level.toString(),
      'estimatedDuration': estimatedDuration,
      'rating': rating,
      'enrollmentCount': enrollmentCount,
    };
  }

  factory Course.fromMap(Map<String, dynamic> map) {
    return Course(
      id: map['id'] ?? '',
      categoryId: map['categoryId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      fields: Map<String, dynamic>.from(map['fields'] ?? {}),
      thumbnailUrl: map['thumbnailUrl'],
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.parse(map['updatedAt']) 
          : DateTime.now(),
      instructorId: map['instructorId'],
      tags: List<String>.from(map['tags'] ?? []),
      level: CourseLevelExtension.fromString(map['level'] ?? 'beginner'),
      estimatedDuration: map['estimatedDuration'] ?? 0,
      rating: (map['rating'] ?? 0.0).toDouble(),
      enrollmentCount: map['enrollmentCount'] ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory Course.fromJson(String source) => Course.fromMap(json.decode(source));

  Course copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? description,
    Map<String, dynamic>? fields,
    String? thumbnailUrl,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? instructorId,
    List<String>? tags,
    CourseLevel? level,
    int? estimatedDuration,
    double? rating,
    int? enrollmentCount,
  }) {
    return Course(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      fields: fields ?? this.fields,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      instructorId: instructorId ?? this.instructorId,
      tags: tags ?? this.tags,
      level: level ?? this.level,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      rating: rating ?? this.rating,
      enrollmentCount: enrollmentCount ?? this.enrollmentCount,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Course && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Course(id: $id, name: $name, categoryId: $categoryId)';
  }
}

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

  static CourseLevel fromString(String level) {
    switch (level.toLowerCase()) {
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