import 'package:flutter/material.dart';
import 'add_course.dart';
import 'existing_courses.dart';
import 'profile_page.dart';
import 'app_styles.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        backgroundColor: AppStyles.primaryColor,
        foregroundColor: AppStyles.white,
      ),
      body: Padding(
        padding: AppStyles.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStyles.spacingL,
            Text('Manage Your Courses', style: AppStyles.titleMedium),
            AppStyles.spacingXS,
            Text('Create and manage your classroom content', style: AppStyles.bodyMediumGrey),
            AppStyles.spacingXL,
            
            Card(
              elevation: 2,
              shape: AppStyles.cardShape,
              child: ListTile(
                contentPadding: AppStyles.cardPadding,
                leading: Icon(Icons.add_circle_outline, size: 28, color: AppStyles.primaryColor),
                title: const Text('Add New Course', style: AppStyles.titleSmall),
                trailing: Icon(Icons.arrow_forward_ios, size: 20, color: AppStyles.primaryColor),
                onTap: () => Navigator.push(context, 
                    MaterialPageRoute(builder: (_) => const AddCourse())),
              ),
            ),
            AppStyles.spacingM,
            Card(
              elevation: 2,
              shape: AppStyles.cardShape,
              child: ListTile(
                contentPadding: AppStyles.cardPadding,
                leading: Icon(Icons.book_outlined, size: 28, color: AppStyles.primaryColor),
                title: const Text('My Courses', style: AppStyles.titleSmall),
                trailing: Icon(Icons.arrow_forward_ios, size: 20, color: AppStyles.primaryColor),
                onTap: () => Navigator.push(context, 
                    MaterialPageRoute(builder: (_) => const ExistingCourses())),
              ),
            ),
            AppStyles.spacingM,
            Card(
              elevation: 2,
              shape: AppStyles.cardShape,
              child: ListTile(
                contentPadding: AppStyles.cardPadding,
                leading: Icon(Icons.person_outlined, size: 28, color: AppStyles.primaryColor),
                title: const Text('Profile', style: AppStyles.titleSmall),
                trailing: Icon(Icons.arrow_forward_ios, size: 20, color: AppStyles.primaryColor),
                onTap: () => Navigator.push(context, 
                    MaterialPageRoute(builder: (_) => const ProfilePage(designation: 'Teacher'))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}