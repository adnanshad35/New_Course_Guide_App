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
      appBar: AppBar(
        title: Text(widget.courseName),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.note_add, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text(
                        'No content yet',
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your teacher hasn\'t added any materials',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final content = item['content'] ?? '';
                    final type = item['type'] ?? '';
                    final title = item['title'] ?? '';
                    final isLink = content.startsWith('http');

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: Icon(
                          _getIconForType(type),
                          color: Colors.blue.shade800,
                        ),
                        title: Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: isLink ? () => openLink(content) : null,
                              child: Text(
                                content,
                                style: isLink
                                    ? TextStyle(
                                        color: Colors.blue.shade700,
                                        decoration: TextDecoration.underline,
                                      )
                                    : null,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'notice':
        return Icons.announcement;
      case 'marks':
        return Icons.assessment;
      case 'assignment':
        return Icons.assignment;
      default:
        return Icons.description;
    }
  }
}