import 'package:flutter/material.dart';
import '../models/course.dart';

class CourseProvider with ChangeNotifier {
  final List<Course> _courses = [
    Course(
      id: '1',
      categoryId: '1',
      name: 'Introduction to Python',
      description: 'Learn Python basics for data science',
      fields: {'duration': '10 hours', 'level': 'Beginner'},
    ),
    Course(
      id: '2',
      categoryId: '1',
      name: 'Machine Learning Fundamentals',
      description: 'Understanding ML algorithms and concepts',
      fields: {'duration': '15 hours', 'level': 'Intermediate'},
    ),
    Course(
      id: '3',
      categoryId: '2',
      name: 'Thermodynamics',
      description: 'Basic principles of thermodynamics',
      fields: {'duration': '12 hours', 'level': 'Beginner'},
    ),
  ];

  List<Course> get courses => List.from(_courses);

  List<Course> getCoursesByCategory(String categoryId) {
    return _courses.where((c) => c.categoryId == categoryId).toList();
  }

  void addCourse(Course course) {
    _courses.add(course);
    notifyListeners();
  }

  void updateCourse(Course course) {
    final index = _courses.indexWhere((c) => c.id == course.id);
    if (index != -1) {
      _courses[index] = course;
      notifyListeners();
    }
  }

  void deleteCourse(String courseId) {
    _courses.removeWhere((c) => c.id == courseId);
    notifyListeners();
  }

  Course? getCourseById(String id) {
    try {
      return _courses.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}