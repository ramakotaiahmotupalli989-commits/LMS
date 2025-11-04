import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/course_service.dart';

class CourseProvider with ChangeNotifier {
  final CourseService _service = CourseService();

  List<Course> _courses = [];
  bool _isLoading = false;

  List<Course> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;

  Future<void> fetchCourses() async {
    _isLoading = true;
    notifyListeners();
    try {
      _courses = await _service.getCourses();
    } catch (e) {
      debugPrint('Error fetching courses: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCourse({
    required String name,
    required String description,
    required String duration,
    required CourseLevel level,
    required double price,
    required int categoryId,
  }) async {
    try {
      final created = await _service.addCourse(
        name: name,
        description: description,
        duration: duration,
        level: level.displayName,
        price: price,
        categoryId: categoryId,
      );
      _courses.add(created);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding course: $e');
      rethrow;
    }
  }

  Future<void> updateCourse({
    required int id,
    String? name,
    String? description,
    String? duration,
    CourseLevel? level,
    double? price,
    int? categoryId,
  }) async {
    try {
      final updated = await _service.updateCourse(
        id: id,
        name: name,
        description: description,
        duration: duration,
        level: level?.displayName,
        price: price,
        categoryId: categoryId,
      );

      final index = _courses.indexWhere((c) => c.id == id);
      if (index != -1) {
        _courses[index] = updated;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating course: $e');
      rethrow;
    }
  }

  Future<void> deleteCourse(int id) async {
    try {
      await _service.deleteCourse(id);
      _courses.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting course: $e');
      rethrow;
    }
  }

  List<Course> getCoursesByCategory(int categoryId) {
    return _courses.where((c) => c.categoryId == categoryId).toList();
  }

  Course? getCourseById(int id) {
    try {
      return _courses.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
