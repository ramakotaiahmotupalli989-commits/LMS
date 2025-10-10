import 'package:flutter/material.dart';
import '../models/category.dart';

class CategoryProvider with ChangeNotifier {
  final List<Category> _categories = [
    Category(id: '1', name: 'Data Science', description: 'Learn data science fundamentals'),
    Category(id: '2', name: 'Mechanical', description: 'Mechanical engineering courses'),
    Category(id: '3', name: 'Electrical', description: 'Electrical engineering courses'),
  ];

  List<Category> get categories => List.from(_categories);

  void addCategory(Category category) {
    _categories.add(category);
    notifyListeners();
  }

  void updateCategory(Category category) {
    final index = _categories.indexWhere((c) => c.id == category.id);
    if (index != -1) {
      _categories[index] = category;
      notifyListeners();
    }
  }

  void deleteCategory(String categoryId) {
    _categories.removeWhere((c) => c.id == categoryId);
    notifyListeners();
  }

  Category? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}