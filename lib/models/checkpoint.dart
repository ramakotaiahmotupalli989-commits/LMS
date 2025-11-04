class Checkpoint {
  final String id;
  final String courseId;
  final String categoryId;
  final String videoId;
  final int timeInSeconds;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;

  Checkpoint({
    required this.id,
    required this.courseId,
    required this.categoryId,
    required this.videoId,
    required this.timeInSeconds,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'courseId': courseId,
      'categoryId': categoryId,
      'videoId': videoId,
      'timeInSeconds': timeInSeconds,
      'question': question,
      'choices': options,
      'correctAnswerIndex': correctAnswerIndex,
    };
  }

  factory Checkpoint.fromMap(Map<String, dynamic> map) {
    return Checkpoint(
      id: map['id'],
      courseId: map['courseId'],
      categoryId: map['categoryId'],
      videoId: map['videoId'],
      timeInSeconds: map['timeInSeconds'],
      question: map['question'],
      options: (map['options'] as List<dynamic>?)?.cast<String>() ?? [],
      correctAnswerIndex: map['correctAnswerIndex'],
    );
  }
}
