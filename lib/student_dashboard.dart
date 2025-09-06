import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'course_detail_student.dart';
import 'app_styles.dart';

final supabase = Supabase.instance.client;

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  List<Map<String, dynamic>> joinedCourses = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchJoinedCourses();
  }

  Future<void> fetchJoinedCourses() async {
    setState(() => loading = true);
    try {
      final userEmail = supabase.auth.currentUser?.email;
      if (userEmail == null) {
        setState(() => loading = false);
        return;
      }

      final response = await supabase
          .from('student_courses')
          .select('course_code, course_name, unique_code')
          .eq('student_email', userEmail);

      setState(() {
        joinedCourses = (response as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching courses: $e')),
      );
    }
  }

  Future<void> joinCourse() async {
    final codeController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Join a Course'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the unique code provided by your teacher'),
            AppStyles.spacingM,
            TextField(
              controller: codeController,
              decoration: AppStyles.inputDecoration.copyWith(labelText: 'Course Code'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final code = codeController.text.trim();
              if (code.isEmpty) return;

              try {
                final course = await supabase
                    .from('courses')
                    .select()
                    .eq('unique_code', code)
                    .maybeSingle();

                if (course == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid course code')),
                  );
                  return;
                }

                final userEmail = supabase.auth.currentUser?.email;
                if (userEmail == null) return;

                final existing = await supabase
                    .from('student_courses')
                    .select()
                    .eq('student_email', userEmail)
                    .eq('unique_code', code)
                    .maybeSingle();

                if (existing != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('You already joined this course')),
                  );
                  return;
                }

                await supabase.from('student_courses').insert({
                  'student_email': userEmail,
                  'course_code': course['course_code'],
                  'course_name': course['course_name'],
                  'unique_code': code,
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Course joined successfully ✅')),
                );

                Navigator.pop(context);
                fetchJoinedCourses();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error joining course: $e')),
                );
              }
            },
            child: const Text('Join Course'),
          ),
        ],
      ),
    );
  }

  void _showMyCourses() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('My Courses'),
        content: loading
            ? const Center(child: CircularProgressIndicator())
            : joinedCourses.isEmpty
                ? const Center(child: Text('No courses joined yet'))
                : SizedBox(
                    width: double.maxFinite,
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: joinedCourses.length,
                      itemBuilder: (context, index) {
                        final course = joinedCourses[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: const Icon(Icons.book_outlined),
                            title: Text(course['course_name'], style: const TextStyle(fontWeight: FontWeight.w500)),
                            subtitle: Text('Code: ${course['unique_code']}'),
                            trailing: const Icon(Icons.arrow_forward),
                            onTap: () {
                              Navigator.pop(context);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CourseDetailStudent(
                                    courseName: course['course_name'],
                                    courseCode: course['course_code'],
                                    uniqueCode: course['unique_code'],
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Dashboard'),
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: AppStyles.white,
      ),
      body: Padding(
        padding: AppStyles.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStyles.spacingL,
            Text('Your Courses', style: AppStyles.titleMedium),
            AppStyles.spacingXS,
            Text('Join new courses or access your existing ones', style: AppStyles.bodyMediumGrey),
            AppStyles.spacingXL,
            
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: joinCourse,
                icon: const Icon(Icons.add),
                label: const Text('Join New Course'),
                style: ElevatedButton.styleFrom(
                  padding: AppStyles.buttonPadding,
                  backgroundColor: AppStyles.primaryColor,
                  foregroundColor: AppStyles.white,
                ),
              ),
            ),
            AppStyles.spacingM,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _showMyCourses,
                icon: const Icon(Icons.book),
                label: const Text('My Courses'),
                style: ElevatedButton.styleFrom(
                  padding: AppStyles.buttonPadding,
                  backgroundColor: AppStyles.lightBlue,
                  foregroundColor: AppStyles.black,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}