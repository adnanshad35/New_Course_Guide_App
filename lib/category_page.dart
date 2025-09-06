import 'package:flutter/material.dart';
import 'teacher_register.dart';
import 'student_register.dart';
import 'app_styles.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Role', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppStyles.primaryColor,
      ),
      body: Padding(
        padding: AppStyles.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStyles.spacingL,
            Text('Join as', style: AppStyles.titleLarge.copyWith(color: AppStyles.darkGrey)),
            AppStyles.spacingXS,
            Text('Please select your role to continue registration', 
                style: AppStyles.bodyMediumGrey),
            AppStyles.spacingXL,
            
            Card(
              elevation: 2,
              shape: AppStyles.cardShape,
              child: ListTile(
                contentPadding: AppStyles.cardPadding,
                leading: Icon(Icons.school_outlined, size: 36, color: AppStyles.primaryColor),
                title: const Text('Teacher', style: AppStyles.titleSmall),
                subtitle: const Text('Create and manage courses, upload resources', 
                    style: AppStyles.bodySmall),
                trailing: Icon(Icons.arrow_forward_ios_rounded, size: 20, color: AppStyles.primaryColor),
                onTap: () => Navigator.push(context, 
                    MaterialPageRoute(builder: (_) => const TeacherRegister())),
              ),
            ),
            
            AppStyles.spacingL,
            
            Card(
              elevation: 2,
              shape: AppStyles.cardShape,
              child: ListTile(
                contentPadding: AppStyles.cardPadding,
                leading: Icon(Icons.person_outlined, size: 36, color: AppStyles.primaryColor),
                title: const Text('Student', style: AppStyles.titleSmall),
                subtitle: const Text('Join courses, access materials, submit assignments', 
                    style: AppStyles.bodySmall),
                trailing: Icon(Icons.arrow_forward_ios_rounded, size: 20, color: AppStyles.primaryColor),
                onTap: () => Navigator.push(context, 
                    MaterialPageRoute(builder: (_) => const StudentRegister())),
              ),
            ),
            
            const Spacer(),
            
            const Center(
              child: Text(
                'You can only select one role during registration',
              //  style: AppStyles.bodySmallGrey,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}