// lib/screens/course_master_screen.dart
import 'package:course_management_system/models/course.dart';
import 'package:course_management_system/providers/category_provider.dart';
import 'package:course_management_system/providers/course_provider.dart';
import 'package:course_management_system/providers/video_provider.dart';
import 'package:course_management_system/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'course_videos_screen.dart';
import 'course_checkpoints_screen.dart';

class CourseMasterScreen extends StatefulWidget {
  @override
  _CourseMasterScreenState createState() => _CourseMasterScreenState();
}

class _CourseMasterScreenState extends State<CourseMasterScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _priceController = TextEditingController();
  CourseLevel _selectedLevel = CourseLevel.beginner;
  int? _selectedCategoryId;
  Course? _editingCourse;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // load categories and courses
    Future.microtask(() {
      Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
      Provider.of<CourseProvider>(context, listen: false).fetchCourses();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _showCourseDialog([Course? course]) {
    _editingCourse = course;
    if (course != null) {
      _nameController.text = course.name;
      _descriptionController.text = course.description;
      _durationController.text = course.duration;
      _priceController.text = course.price.toString();
      _selectedLevel = course.level;
      _selectedCategoryId = course.categoryId;
    } else {
      _nameController.clear();
      _descriptionController.clear();
      _durationController.clear();
      _priceController.clear();
      _selectedLevel = CourseLevel.beginner;
      _selectedCategoryId = null;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_editingCourse == null ? 'Add Course' : 'Edit Course'),
        content: StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Consumer<CategoryProvider>(
                  builder: (context, categoryProvider, child) {
                    final categories = categoryProvider.categories;
                    return DropdownButtonFormField<int>(
                      value: _selectedCategoryId,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem<int>(
                          value: category.id,
                          child: Text(category.name),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategoryId = value;
                        });
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                CustomTextField(
                    controller: _nameController,
                    labelText: 'Course Name',
                    prefixIcon: Icons.book),
                const SizedBox(height: 12),
                CustomTextField(
                    controller: _descriptionController,
                    labelText: 'Description',
                    prefixIcon: Icons.description,
                    maxLines: 3),
                const SizedBox(height: 12),
                CustomTextField(
                    controller: _durationController,
                    labelText: 'Duration (e.g., 10 hours)',
                    prefixIcon: Icons.access_time),
                const SizedBox(height: 12),
                // Level dropdown
                DropdownButtonFormField<CourseLevel>(
                  value: _selectedLevel,
                  decoration: InputDecoration(
                    labelText: 'Level',
                    prefixIcon: Icon(Icons.trending_up),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: CourseLevel.values.map((lvl) {
                    return DropdownMenuItem<CourseLevel>(
                      value: lvl,
                      child: Text(lvl.displayName),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedLevel = value;
                      });
                    }
                  },
                ),
                const SizedBox(height: 12),
                CustomTextField(
                    controller: _priceController,
                    labelText: 'Price (e.g., 199.99)',
                    prefixIcon: Icons.attach_money,
                    keyboardType: TextInputType.number),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _saveCourse,
            child: Text(_editingCourse == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveCourse() async {
    final name = _nameController.text.trim();
    final desc = _descriptionController.text.trim();
    final duration = _durationController.text.trim();
    final priceText = _priceController.text.trim();
    final categoryId = _selectedCategoryId;
    final level = _selectedLevel;

    if (name.isEmpty || desc.isEmpty || categoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please fill in all required fields')));
      return;
    }

    double price = 0.0;
    if (priceText.isNotEmpty) {
      price = double.tryParse(priceText) ?? 0.0;
    }

    setState(() => _isSubmitting = true);
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);

    try {
      if (_editingCourse == null) {
        await courseProvider.addCourse(
          name: name,
          description: desc,
          duration: duration,
          level: level,
          price: price,
          categoryId: categoryId,
        );
      } else {
        await courseProvider.updateCourse(
          id: _editingCourse!.id,
          name: name,
          description: desc,
          duration: duration,
          level: level,
          price: price,
          categoryId: categoryId,
        );
      }
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_editingCourse == null
              ? 'Course added successfully'
              : 'Course updated successfully')));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  void _deleteCourse(int courseId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Course'),
        content: Text(
            'Are you sure you want to delete this course? All videos and checkpoints will also be deleted.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                await Provider.of<CourseProvider>(context, listen: false)
                    .deleteCourse(courseId);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Course deleted successfully')));
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete course: $e')));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Course Master'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCourseDialog(),
        backgroundColor: Colors.purple,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer3<CourseProvider, CategoryProvider, VideoProvider>(
        builder:
            (context, courseProvider, categoryProvider, videoProvider, child) {
          if (courseProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          final courses = courseProvider.courses;

          if (courses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.book_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No courses found',
                      style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              final category =
                  categoryProvider.getCategoryById(course.categoryId);
              final videoCount =
                  videoProvider.getVideosByCourse(course.id.toString()).length;

              return Card(
                elevation: 4,
                margin: EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.purple.shade100,
                    child: Icon(Icons.book, color: Colors.purple),
                  ),
                  title: Text(course.name,
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category?.name ?? 'Unknown Category'),
                      Text(course.description,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (course.duration.isNotEmpty) ...[
                                Chip(
                                    label: Text(course.duration),
                                    backgroundColor: Colors.green.shade100),
                                SizedBox(width: 8),
                              ],
                              Chip(
                                  label: Text(course.level.displayName),
                                  backgroundColor: Colors.orange.shade100),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text('Videos: $videoCount',
                              style: TextStyle(fontWeight: FontWeight.w500)),
                          SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          CourseVideosScreen(course: course)),
                                ),
                                icon: Icon(Icons.video_library),
                                label: Text('Videos'),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          CourseCheckpointsScreen(
                                              course: course)),
                                ),
                                icon: Icon(Icons.quiz),
                                label: Text('Checkpoints'),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              TextButton.icon(
                                onPressed: () => _showCourseDialog(course),
                                icon: Icon(Icons.edit, color: Colors.blue),
                                label: Text('Edit',
                                    style: TextStyle(color: Colors.blue)),
                              ),
                              TextButton.icon(
                                onPressed: () => _deleteCourse(course.id),
                                icon: Icon(Icons.delete, color: Colors.red),
                                label: Text('Delete',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
