import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_styles.dart';

final supabase = Supabase.instance.client;

class TeacherRegister extends StatefulWidget {
  const TeacherRegister({super.key});

  @override
  State<TeacherRegister> createState() => _TeacherRegisterState();
}

class _TeacherRegisterState extends State<TeacherRegister> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _idController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter password';
    if (value.length < 8) return 'Minimum 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(value)) return 'Include at least 1 uppercase';
    if (!RegExp(r'[a-z]').hasMatch(value)) return 'Include at least 1 lowercase';
    if (!RegExp(r'[0-9]').hasMatch(value)) return 'Include at least 1 digit';
    if (!RegExp(r'[!@#\$&*~]').hasMatch(value)) return 'Include at least 1 special character';
    return null;
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final response = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );

      if (response.user != null) {
        await supabase.from('users').insert({
          'email': _emailController.text.trim(),
          'name': _nameController.text.trim(),
          'role': 'teacher',
          'teacher_id': _idController.text.trim(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Registration successful ✅')),
        );
        Navigator.pop(context);
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Registration', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppStyles.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: AppStyles.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppStyles.spacingL,
            Text('Create Teacher Account', style: AppStyles.titleLarge.copyWith(color: AppStyles.darkGrey)),
            AppStyles.spacingXS,
            Text('Fill in your details to create your teacher account', 
                style: AppStyles.bodyMediumGrey),
            AppStyles.spacingXL,
            
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: AppStyles.inputDecoration.copyWith(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline, color: AppStyles.primaryColor),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Enter your name' : null,
                  ),
                  AppStyles.spacingL,
                  TextFormField(
                    controller: _emailController,
                    decoration: AppStyles.inputDecoration.copyWith(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined, color: AppStyles.primaryColor),
                    ),
                    validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
                  ),
                  AppStyles.spacingL,
                  TextFormField(
                    controller: _passController,
                    obscureText: _obscurePassword,
                    decoration: AppStyles.inputDecoration.copyWith(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock_outline, color: AppStyles.primaryColor),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: AppStyles.greyColor,
                        ),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: _validatePassword,
                  ),
                  AppStyles.spacingL,
                  TextFormField(
                    controller: _idController,
                    decoration: AppStyles.inputDecoration.copyWith(
                      labelText: 'Teacher ID',
                      prefixIcon: Icon(Icons.badge_outlined, color: AppStyles.primaryColor),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Enter your teacher ID' : null,
                  ),
                  AppStyles.spacingXXL,
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _register,
                            style: AppStyles.primaryButton,
                            child: const Text('Create Account', style: AppStyles.buttonText),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}