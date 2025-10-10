class Video {
  final String id;
  final String courseId;
  final String categoryId;
  final String title;
  final String url;
  final Map<String, dynamic> parameters;
  final int duration; // in seconds
  final String description;
  Video({
    required this.id,
    required this.courseId,
    required this.categoryId,
    required this.title,
    required this.url,
    required this.parameters,
    required this.duration,
    this.description=''
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseId': courseId,
      'categoryId': categoryId,
      'title': title,
      'url': url,
      'parameters': parameters,
      'duration': duration,
      'description': description,
    };
  }
  factory Video.fromMap(Map<String, dynamic> map) {
    return Video(
      id: map['id'],
      courseId: map['courseId'],
      categoryId: map['categoryId'],
      title: map['title'],
      url: map['url'],
      parameters: Map<String, dynamic>.from(map['parameters'] ?? {}),
      duration: map['duration'] ?? 0,
      description: map['description'] ?? '',
    );
  }
}