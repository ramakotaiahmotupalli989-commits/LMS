import 'package:course_management_system/screens/admin/course_master_screen.dart';
import 'package:course_management_system/screens/admin/enrollment_screen.dart';
import 'package:course_management_system/screens/user/course_list_screen.dart';
import 'package:course_management_system/screens/user/users_progress_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/course.dart';
import '../../providers/course_provider.dart';
import '../../providers/video_provider.dart';
import '../../providers/user_progress_provider.dart';
import 'category_selection_screen.dart';
import 'video_player_screen.dart';
import '../auth/login_screen.dart';
import 'user_profile screen.dart';

class UserDashboard extends StatelessWidget {
  final String username;

  const UserDashboard({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    final courseProvider = Provider.of<CourseProvider>(context);
    final videoProvider = Provider.of<VideoProvider>(context);
    final progressProvider = Provider.of<UserProgressProvider>(context);
    final ImageProvider userAvatar = const AssetImage('lib/images/avatar.jpg');

    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': Icons.category,
        'title': 'Categories',
        'screen': CategorySelectionScreen(),
        'color': Colors.deepOrangeAccent,
      },
      {
        'icon': Icons.book,
        'title': 'Courses',
        'screen': CategorySelectionScreen(),
        'color': Colors.teal,
      },
      {
        'icon': Icons.video_library,
        'title': 'Videos',
        'screen': UserVideoScreen(
          course: courseProvider.courses.isNotEmpty
              ? courseProvider.courses.first
              : Course(id: '0', name: 'No Course', description: '', categoryId: ''),
          videos: videoProvider.videos,
        ),
        'color': Colors.indigo,
      },
      {
        'icon': Icons.bar_chart,
        'title': 'Progress',
        'screen': UserProgressScreen(courses: courseProvider.courses),
        'color': Colors.deepPurple,
      },
      {
        'icon': Icons.lock,
        'title': 'Enrollment',
        'screen': CourseEnrollmentScreen(userId: int.tryParse(username) ?? 0),
        'color': Colors.orange,
      },
      {
        'icon': Icons.logout,
        'title': 'Logout',
        'screen': const LoginPage(),
        'color': Colors.redAccent,
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 280,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(255, 5, 224, 244),
                    Color.fromARGB(255, 146, 197, 217),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: 40,
                    left: 20,
                    child: CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white.withOpacity(0.15),
                    ),
                  ),
                  Positioned(
                    top: 60,
                    right: 50,
                    child: CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white.withOpacity(0.1),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 46,
                            backgroundImage: userAvatar,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Welcome $username',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 28, vertical: 10),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                            elevation: 6,
                            shadowColor: Colors.black54,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserProfileScreen(
                                  userEmail: username,
                                  userCourses: courseProvider.courses,
                                ),
                              ),
                            );
                          },
                          child: const Text(
                            'Profile',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade300,
                      blurRadius: 15,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: GridView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
                  itemCount: menuItems.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final item = menuItems[index];
                    return GestureDetector(
                      onTap: () {
                        if (item['screen'] != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => item['screen'],
                            ),
                          );
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.shade300,
                              blurRadius: 8,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor:
                                  item['color'].withOpacity(0.15),
                              child: Icon(
                                item['icon'],
                                color: item['color'],
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item['title'],
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: Colors.grey.shade900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
