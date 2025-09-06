import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

final supabase = Supabase.instance.client;

class CourseDetailTeacher extends StatefulWidget {
  final String courseName;
  final String courseCode;
  final String uniqueCode;

  const CourseDetailTeacher({
    super.key,
    required this.courseName,
    required this.courseCode,
    required this.uniqueCode,
  });

  @override
  State<CourseDetailTeacher> createState() => _CourseDetailTeacherState();
}

class _CourseDetailTeacherState extends State<CourseDetailTeacher> {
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

  Future<void> deleteItem(String id) async {
    try {
      await supabase.from('classroom_items').delete().eq('id', id);
      fetchItems();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting item: $e')),
      );
    }
  }

  void showAddEditDialog({Map? item}) {
    final typeController = TextEditingController(text: item?['type'] ?? '');
    final titleController = TextEditingController(text: item?['title'] ?? '');
    final contentController = TextEditingController(text: item?['content'] ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? 'Add Item' : 'Edit Item'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: typeController,
                decoration: const InputDecoration(labelText: 'Type (Notice/Marks/Other)'),
              ),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: contentController,
                decoration: const InputDecoration(
                    labelText: 'Content (You can add a URL here)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              try {
                if (item == null) {
                  // Add new item
                  await supabase.from('classroom_items').insert({
                    'course_code': widget.courseCode,
                    'type': typeController.text,
                    'title': titleController.text,
                    'content': contentController.text,
                  });
                } else {
                  // Update existing item
                  await supabase.from('classroom_items').update({
                    'type': typeController.text,
                    'title': titleController.text,
                    'content': contentController.text,
                  }).eq('id', item['id']);
                }
                Navigator.pop(context);
                fetchItems();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error saving item: $e')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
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
              ? const Center(child: Text('No items yet. Click + to add.'))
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
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => showAddEditDialog(item: item),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => deleteItem(item['id']),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
