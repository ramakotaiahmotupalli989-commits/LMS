import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';

class CourseService {
  final String baseUrl = "http://16.170.31.99:8000/api";

  // GET all courses
  Future<List<Course>> getCourses() async {
    final response = await http.get(Uri.parse('$baseUrl/courses/'));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => Course.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load courses');
    }
  }

  // CREATE course
  Future<Course> addCourse({
    required String name,
    required String description,
    required String duration,
    required String level,
    required double price,
    required int categoryId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/courses/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'description': description,
        'duration': duration,
        'level': level,
        'price': price,
        'category_id': categoryId,
      }),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to add course');
    }
  }

  // UPDATE course
  Future<Course> updateCourse({
    required int id,
    String? name,
    String? description,
    String? duration,
    String? level,
    double? price,
    int? categoryId,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/courses/$id/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        if (name != null) 'name': name,
        if (description != null) 'description': description,
        if (duration != null) 'duration': duration,
        if (level != null) 'level': level,
        if (price != null) 'price': price,
        if (categoryId != null) 'category_id': categoryId,
      }),
    );

    if (response.statusCode == 200) {
      return Course.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update course');
    }
  }

  // DELETE course
  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/courses/$id/'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Failed to delete course');
    }
  }
}
