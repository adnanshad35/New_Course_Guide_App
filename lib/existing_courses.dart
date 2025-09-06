import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'course_detail_teacher.dart';

final supabase = Supabase.instance.client;

class ExistingCourses extends StatefulWidget {
  const ExistingCourses({super.key});

  @override
  State<ExistingCourses> createState() => _ExistingCoursesState();
}

class _ExistingCoursesState extends State<ExistingCourses> {
  List courses = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchCourses();
  }

  Future<void> fetchCourses() async {
    setState(() => loading = true);
    try {
      final response = await supabase
          .from('courses')
          .select('*')
          .eq('teacher_id', supabase.auth.currentUser!.id)
          .order('created_at', ascending: false);

      setState(() {
        courses = response as List<dynamic>? ?? [];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error fetching courses: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Existing Courses')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : courses.isEmpty
              ? const Center(child: Text('No courses found. Add a new course!'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text(course['course_name'] ?? ''),
                        subtitle: Text(
                            'Code: ${course['course_code'] ?? ''} | Unique: ${course['unique_code'] ?? ''}'),
                        trailing: const Icon(Icons.arrow_forward),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CourseDetailTeacher(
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
    );
  }
}
