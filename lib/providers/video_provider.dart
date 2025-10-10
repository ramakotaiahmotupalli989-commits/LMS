import 'package:flutter/material.dart';
import '../models/video.dart';
import '../models/checkpoint.dart';

class VideoProvider with ChangeNotifier {
  final List<Video> _videos = [
    Video(
      id: '1',
      courseId: '1',
      categoryId: '1',
      title: 'Python Basics - Variables',
      url: 'https://example.com/video1.mp4',
      parameters: {'quality': '1080p', 'tags': ['python', 'variables']},
      duration: 600,
    ),
    Video(
      id: '2',
      courseId: '1',
      categoryId: '1',
      title: 'Python Basics - Functions',
      url: 'https://example.com/video2.mp4',
      parameters: {'quality': '1080p', 'tags': ['python', 'functions']},
      duration: 900,
    ),
  ];

  final List<Checkpoint> _checkpoints = [
    Checkpoint(
      id: '1',
      courseId: '1',
      categoryId: '1',
      videoId: '1',
      timeInSeconds: 300,
      question: 'What is a variable in Python?',
      options: [
        'A container for storing data',
        'A type of loop',
        'A function',
        'A class',
      ],
      correctAnswerIndex: 0,
    ),
    Checkpoint(
      id: '2',
      courseId: '1',
      categoryId: '1',
      videoId: '1',
      timeInSeconds: 500,
      question: 'Which symbol is used for assignment in Python?',
      options: ['==', '=', '!=', '==='],
      correctAnswerIndex: 1,
    ),
  ];

  List<Video> get videos => List.from(_videos);
  List<Checkpoint> get checkpoints => List.from(_checkpoints);

  List<Video> getVideosByCourse(String courseId) {
    return _videos.where((v) => v.courseId == courseId).toList();
  }

  List<Checkpoint> getCheckpointsByVideo(String videoId) {
    return _checkpoints.where((c) => c.videoId == videoId).toList();
  }

  void addVideo(Video video) {
    _videos.add(video);
    notifyListeners();
  }

  void addCheckpoint(Checkpoint checkpoint) {
    _checkpoints.add(checkpoint);
    notifyListeners();
  }

  void updateCheckpoint(Checkpoint checkpoint) {
    final index = _checkpoints.indexWhere((c) => c.id == checkpoint.id);
    if (index != -1) {
      _checkpoints[index] = checkpoint;
      notifyListeners();
    }
  }

  void updateVideo(Video video) {
    final index = _videos.indexWhere((v) => v.id == video.id);
    if (index != -1) {
      _videos[index] = video;
      notifyListeners();
    }
  }

  void deleteVideo(String videoId) {
    _videos.removeWhere((v) => v.id == videoId);
    _checkpoints.removeWhere((c) => c.videoId == videoId);
    notifyListeners();
  }

  void deleteCheckpoint(String checkpointId) {
    _checkpoints.removeWhere((c) => c.id == checkpointId);
    notifyListeners();
  }

  Video? getVideoById(String id) {
    try {
      return _videos.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }
}