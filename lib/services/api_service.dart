import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://16.170.31.99:8000';

  /// Login method: returns token as String
  Future<String> login(String username, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');

    try {
      final resp = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/x-www-form-urlencoded',
              'Accept': 'application/json',
            },
            body: {
              'username': username,
              'email': username,
              'password': password,
            },
          )
          .timeout(const Duration(seconds: 20));

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        final map = jsonDecode(resp.body) as Map<String, dynamic>;
        final token = map['access_token'] ?? map['token'];
        if (token == null || token.isEmpty) {
          throw Exception('Login failed: No token received');
        }
        return token as String;
      } else if (resp.statusCode == 401) {
        throw Exception('Incorrect username or password');
      } else {
        throw Exception('Login failed (${resp.statusCode}): ${resp.body}');
      }
    } on TimeoutException {
      throw Exception('Request timed out. Check your internet connection.');
    } catch (e) {
      throw Exception('Login error: $e');
    }
  }

  /// Optional: Fetch user info after login
  Future<Map<String, dynamic>> getMe(String token) async {
    final url = Uri.parse('$baseUrl/auth/me');

    try {
      final resp = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 20));

      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to fetch user (${resp.statusCode}): ${resp.body}');
      }
    } on TimeoutException {
      throw Exception('Request timed out. Check your internet connection.');
    } catch (e) {
      throw Exception('Error fetching user info: $e');
    }
  }
}
