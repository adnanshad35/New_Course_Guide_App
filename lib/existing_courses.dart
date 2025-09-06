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
      appBar: AppBar(
        title: const Text('My Courses'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : courses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.book, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'No courses yet',
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add a new course to get started',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          Icons.book_outlined,
                          color: Colors.blue.shade800,
                        ),
                        title: Text(
                          course['course_name'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Code: ${course['course_code'] ?? ''}'),
                            Text('Unique: ${course['unique_code'] ?? ''}'),
                          ],
                        ),
                        trailing: Icon(
                          Icons.arrow_forward,
                          color: Colors.blue.shade800,
                        ),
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
