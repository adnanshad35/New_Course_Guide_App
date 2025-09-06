import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'course_detail_teacher.dart';
import 'app_styles.dart'; // Import our style file

final supabase = Supabase.instance.client;

class AddCourse extends StatefulWidget {
  const AddCourse({super.key});

  @override
  State<AddCourse> createState() => _AddCourseState();
}

class _AddCourseState extends State<AddCourse> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _uniqueCodeController = TextEditingController();
  bool _loading = false;

  Future<void> _addCourse() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      // Check if unique_code already exists
      final existing = await supabase
          .from('courses')
          .select('*')
          .eq('unique_code', _uniqueCodeController.text.trim());

      if ((existing as List).isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unique code already exists!')),
        );
        setState(() => _loading = false);
        return;
      }

      // Insert new course and get inserted row
      final response = await supabase.from('courses').insert({
        'course_name': _nameController.text.trim(),
        'course_code': _codeController.text.trim(),
        'unique_code': _uniqueCodeController.text.trim(),
        'teacher_id': supabase.auth.currentUser!.id,
      }).select();

      if (response != null && response.isNotEmpty) {
        final course = response.first;

        // Redirect to CourseDetailTeacher page
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => CourseDetailTeacher(
              courseName: course['course_name'],
              courseCode: course['course_code'],
              uniqueCode: course['unique_code'],
            ),
          ),
        );
      }

      // Clear fields (optional, since we redirect)
      _nameController.clear();
      _codeController.clear();
      _uniqueCodeController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding course: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Course'),
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: AppStyles.white,
      ),
      body: Padding(
        padding: AppStyles.screenPadding,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppStyles.spacingL,
              Text('Create New Course', style: AppStyles.titleMedium),
              AppStyles.spacingXS,
              Text('Fill in the details to create a new course', 
                  style: AppStyles.bodyMediumGrey),
              AppStyles.spacingXL,
              
              TextFormField(
                controller: _nameController,
                decoration: AppStyles.inputDecoration.copyWith(
                  labelText: 'Course Name',
                  prefixIcon: Icon(Icons.book_outlined, color: AppStyles.primaryColor),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter course name' : null,
              ),
              AppStyles.spacingL,
              TextFormField(
                controller: _codeController,
                decoration: AppStyles.inputDecoration.copyWith(
                  labelText: 'Course Code',
                  prefixIcon: Icon(Icons.code_outlined, color: AppStyles.primaryColor),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter course code' : null,
              ),
              AppStyles.spacingL,
              TextFormField(
                controller: _uniqueCodeController,
                decoration: AppStyles.inputDecoration.copyWith(
                  labelText: 'Unique Code',
                  prefixIcon: Icon(Icons.vpn_key_outlined, color: AppStyles.primaryColor),
                  helperText: 'Students will use this code to join your course',
                ),
                validator: (v) => v == null || v.isEmpty ? 'Enter unique code' : null,
              ),
              AppStyles.spacingXL,
              
              SizedBox(
                width: double.infinity,
                height: 52,
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _addCourse,
                        style: AppStyles.primaryButton,
                        child: const Text('Create Course', style: AppStyles.buttonText),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
