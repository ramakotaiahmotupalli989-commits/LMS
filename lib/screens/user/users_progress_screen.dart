import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_progress_provider.dart';
import '../../providers/video_provider.dart';
import '../../models/course.dart';

class UserProgressScreen extends StatelessWidget {
  final List<Course> courses;

  const UserProgressScreen({super.key, required this.courses});

  @override
  Widget build(BuildContext context) {
    // Remove UserProvider if you don't have it
    // final userId = Provider.of<UserProvider>(context, listen: false).user.id;

    final videoProvider = Provider.of<VideoProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text("My Progress")),
      body: Consumer<UserProgressProvider>(
        builder: (context, progressProvider, child) {
          return ListView.builder(
            itemCount: courses.length,
            itemBuilder: (context, index) {
              final course = courses[index];

              // Get list of videos for this course
              final courseVideos =
                  videoProvider.getVideosByCourse(course.id.toString());

              // Pass courseVideos to getCourseProgress
              final progress = progressProvider.getCourseProgress(
                  course.id.toString(), courseVideos);

              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(course.name),
                  subtitle: LinearProgressIndicator(
                    value: progress.clamp(0.0, 100.0) / 100,
                    backgroundColor: Colors.grey.shade300,
                    color: Colors.blue,
                  ),
                  trailing: Text("${progress.toStringAsFixed(0)}%"),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
