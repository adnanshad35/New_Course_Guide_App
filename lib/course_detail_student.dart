import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

final supabase = Supabase.instance.client;

class CourseDetailStudent extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final String uniqueCode;

  const CourseDetailStudent({
    super.key,
    required this.courseName,
    required this.courseCode,
    required this.uniqueCode,
  });

  @override
  State<CourseDetailStudent> createState() => _CourseDetailStudentState();
}

class _CourseDetailStudentState extends State<CourseDetailStudent> {
  List items = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchItems();
  }

  Future<void> fetchItems() async {
    try {
      final response = await supabase
          .from('classroom_items')
          .select('*')
          .eq('course_code', widget.courseCode)
          .order('created_at', ascending: false);

      setState(() {
        items = response as List<dynamic>? ?? [];
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching items: $e')),
      );
    }
  }

  Future<void> openLink(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open link')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.courseName} - ${widget.courseCode}')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? const Center(child: Text('No items yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final content = item['content'] ?? '';
                    final type = item['type'] ?? '';
                    final title = item['title'] ?? '';

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        title: Text('$type: $title'),
                        subtitle: GestureDetector(
                          onTap: () {
                            if (content.startsWith('http')) {
                              openLink(content);
                            }
                          },
                          child: Text(
                            content,
                            style: content.startsWith('http')
                                ? const TextStyle(
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  )
                                : const TextStyle(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
