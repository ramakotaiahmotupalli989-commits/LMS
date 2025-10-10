import 'package:flutter/material.dart';
import '../models/video.dart';

class UserProgressProvider extends ChangeNotifier {
  // Stores progress as: {courseId: {videoId: progressPercentage}}
  final Map<String, Map<String, double>> _progressData = {};

  /// Get overall course progress (0-100)
  double getCourseProgress(String courseId, List<Video> videos) {
    if (videos.isEmpty) return 0.0;

    double total = 0.0;

    for (var video in videos) {
      total += _progressData[courseId]?[video.id] ?? 0.0;
    }

    return total / videos.length;
  }

  /// Get progress of a single video (0-100)
  double getVideoProgress(String courseId, String videoId) {
    return _progressData[courseId]?[videoId] ?? 0.0;
  }

  /// Update progress for a specific video based on answered checkpoints
  void updateVideoProgress({
    required String courseId,
    required String videoId,
    required int answeredCheckpoints,
    required int totalCheckpoints,
  }) {
    if (totalCheckpoints == 0) return;

    final progress = (answeredCheckpoints / totalCheckpoints * 100).clamp(0.0, 100.0);

    // Initialize course map if it doesn't exist
    _progressData.putIfAbsent(courseId, () => {});
    _progressData[courseId]![videoId] = progress;

    notifyListeners();
  }

  /// Reset all progress for a course
  void resetCourseProgress(String courseId) {
    _progressData.remove(courseId);
    notifyListeners();
  }

  /// Reset progress for a single video
  void resetVideoProgress(String courseId, String videoId) {
    _progressData[courseId]?.remove(videoId);
    notifyListeners();
  }

  /// Reset all progress completely
  void resetAllProgress() {
    _progressData.clear();
    notifyListeners();
  }
}
