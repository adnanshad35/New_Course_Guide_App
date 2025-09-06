import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'course_detail_student.dart';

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
        joinedCourses =
            (response as List<dynamic>).map((e) => e as Map<String, dynamic>).toList();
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
        title: const Text('Join Course'),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(labelText: 'Enter Teacher Unique Code'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final code = codeController.text.trim();
              if (code.isEmpty) return;

              try {
                // Check if the course exists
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

                // Check if student already joined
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

                // Insert into student_courses table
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
            child: const Text('Join'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(onPressed: joinCourse, child: const Text('Join Course')),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('My Courses'),
                    content: loading
                        ? const CircularProgressIndicator()
                        : joinedCourses.isEmpty
                            ? const Text('No courses joined yet')
                            : SizedBox(
                                width: double.maxFinite,
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: joinedCourses.length,
                                  itemBuilder: (context, index) {
                                    final course = joinedCourses[index];
                                    return ListTile(
                                      title: Text(course['course_name']),
                                      subtitle: Text('Code: ${course['unique_code']}'),
                                      onTap: () {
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
                                    );
                                  },
                                ),
                              ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
                    ],
                  ),
                );
              },
              child: const Text('Existing Courses'),
            ),
          ],
        ),
      ),
    );
  }
}
