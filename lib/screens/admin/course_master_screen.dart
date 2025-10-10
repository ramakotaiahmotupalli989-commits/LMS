import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/video_provider.dart';
import '../../models/course.dart';
import '../../widgets/custom_text_field.dart';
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
  final _levelController = TextEditingController();
  String? _selectedCategoryId;
  Course? _editingCourse;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    _levelController.dispose();
    super.dispose();
  }

  void _showCourseDialog([Course? course]) {
    _editingCourse = course;
    if (course != null) {
      _nameController.text = course.name;
      _descriptionController.text = course.description;
      _selectedCategoryId = course.categoryId;
      _durationController.text = course.fields['duration'] ?? '';
      _levelController.text = course.fields['level'] ?? '';
    } else {
      _nameController.clear();
      _descriptionController.clear();
      _durationController.clear();
      _levelController.clear();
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
                    return DropdownButtonFormField<String>(
                      value: _selectedCategoryId,
                      decoration: InputDecoration(
                        labelText: 'Category',
                        prefixIcon: Icon(Icons.category),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      items: categoryProvider.categories.map((category) {
                        return DropdownMenuItem(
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
                SizedBox(height: 16),
                CustomTextField(
                  controller: _nameController,
                  labelText: 'Course Name',
                  prefixIcon: Icons.book,
                ),
                SizedBox(height: 16),
                CustomTextField(
                  controller: _descriptionController,
                  labelText: 'Description',
                  prefixIcon: Icons.description,
                  maxLines: 3,
                ),
                SizedBox(height: 16),
                CustomTextField(
                  controller: _durationController,
                  labelText: 'Duration (e.g., "10 hours")',
                  prefixIcon: Icons.access_time,
                ),
                SizedBox(height: 16),
                CustomTextField(
                  controller: _levelController,
                  labelText: 'Level (e.g., "Beginner")',
                  prefixIcon: Icons.trending_up,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _saveCourse,
            child: Text(_editingCourse == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _saveCourse() {
    if (_nameController.text.isEmpty || 
        _descriptionController.text.isEmpty || 
        _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all required fields')),
      );
      return;
    }

    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    final course = Course(
      id: _editingCourse?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      categoryId: _selectedCategoryId!,
      name: _nameController.text,
      description: _descriptionController.text,
      fields: {
        'duration': _durationController.text,
        'level': _levelController.text,
      },
    );

    if (_editingCourse == null) {
      courseProvider.addCourse(course);
    } else {
      courseProvider.updateCourse(course);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_editingCourse == null ? 'Course added successfully' : 'Course updated successfully'),
      ),
    );
  }

  void _deleteCourse(String courseId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Course'),
        content: Text('Are you sure you want to delete this course? All videos and checkpoints will also be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<CourseProvider>(context, listen: false).deleteCourse(courseId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Course deleted successfully')),
              );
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
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCourseDialog(),
        backgroundColor: Colors.purple,
        child: Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer3<CourseProvider, CategoryProvider, VideoProvider>(
        builder: (context, courseProvider, categoryProvider, videoProvider, child) {
          final courses = courseProvider.courses;
          
          if (courses.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.book_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No courses found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];
              final category = categoryProvider.getCategoryById(course.categoryId);
              final videoCount = videoProvider.getVideosByCourse(course.id).length;
              
              return Card(
                elevation: 4,
                margin: EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.purple.shade100,
                    child: Icon(Icons.book, color: Colors.purple),
                  ),
                  title: Text(
                    course.name,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category?.name ?? 'Unknown Category'),
                      Text(course.description, maxLines: 2, overflow: TextOverflow.ellipsis),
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
                              if (course.fields['duration'] != null) ...[
                                Chip(
                                  label: Text(course.fields['duration']),
                                  backgroundColor: Colors.green.shade100,
                                ),
                                SizedBox(width: 8),
                              ],
                              if (course.fields['level'] != null)
                                Chip(
                                  label: Text(course.fields['level']),
                                  backgroundColor: Colors.orange.shade100,
                                ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text('Videos: $videoCount', style: TextStyle(fontWeight: FontWeight.w500)),
                          SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CourseVideosScreen(course: course),
                                  ),
                                ),
                                icon: Icon(Icons.video_library),
                                label: Text('Videos'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => CourseCheckpointsScreen(course: course),
                                  ),
                                ),
                                icon: Icon(Icons.quiz),
                                label: Text('Checkpoints'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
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
                                label: Text('Edit', style: TextStyle(color: Colors.blue)),
                              ),
                              TextButton.icon(
                                onPressed: () => _deleteCourse(course.id),
                                icon: Icon(Icons.delete, color: Colors.red),
                                label: Text('Delete', style: TextStyle(color: Colors.red)),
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