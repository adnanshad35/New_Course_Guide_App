import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app_styles.dart';

final supabase = Supabase.instance.client;

class StudentRegister extends StatefulWidget {
  const StudentRegister({super.key});

  @override
  State<StudentRegister> createState() => _StudentRegisterState();
}

class _StudentRegisterState extends State<StudentRegister> {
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
          'role': 'student',
          'student_id': _idController.text.trim(),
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
        title: const Text('Student Registration'),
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
              Text('Create Student Account', style: AppStyles.titleMedium),
              AppStyles.spacingXS,
              Text('Fill in your details to get started', style: AppStyles.bodyMediumGrey),
              AppStyles.spacingXL,
              
              TextFormField(
                controller: _nameController,
                decoration: AppStyles.inputDecoration.copyWith(labelText: 'Full Name'),
                validator: (v) => v == null || v.isEmpty ? 'Enter your name' : null,
              ),
              AppStyles.spacingM,
              TextFormField(
                controller: _emailController,
                decoration: AppStyles.inputDecoration.copyWith(labelText: 'Email'),
                validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
              ),
              AppStyles.spacingM,
              TextFormField(
                controller: _passController,
                obscureText: _obscurePassword,
                decoration: AppStyles.inputDecoration.copyWith(
                  labelText: 'Password',
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: _validatePassword,
              ),
              AppStyles.spacingM,
              TextFormField(
                controller: _idController,
                decoration: AppStyles.inputDecoration.copyWith(labelText: 'Student ID'),
                validator: (v) => v == null || v.isEmpty ? 'Enter your student ID' : null,
              ),
              AppStyles.spacingXL,
              
              SizedBox(
                width: double.infinity,
                height: 50,
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _register,
                        style: AppStyles.primaryButton,
                        child: const Text('Register', style: AppStyles.buttonText),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}