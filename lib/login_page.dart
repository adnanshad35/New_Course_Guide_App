import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'teacher_dashboard.dart';
import 'student_dashboard.dart';
import 'app_styles.dart';

final supabase = Supabase.instance.client;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _loading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final response = await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );

      final sessionUser = response.user;
      if (sessionUser != null) {
        final data = await supabase
            .from('users')
            .select('role')
            .eq('email', _emailController.text.trim())
            .maybeSingle();

        if (data == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User info not found in database')),
          );
          return;
        }

        final role = data['role'];
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Login successful ✅')),
        );

        if (role == 'teacher') {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const TeacherDashboard()));
        } else if (role == 'student') {
          Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const StudentDashboard()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Role not defined for this user')),
          );
        }
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unexpected error: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold)),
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
            Center(
              child: Icon(Icons.school_outlined, size: 70, color: AppStyles.primaryColor),
            ),
            AppStyles.spacingXL,
            Text('Welcome Back', style: AppStyles.titleLarge.copyWith(color: AppStyles.darkGrey)),
            AppStyles.spacingXS,
            Text('Sign in to access your courses', style: AppStyles.bodyMediumGrey),
            AppStyles.spacingXXL,
            
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _emailController,
                    decoration: AppStyles.inputDecoration.copyWith(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined, color: AppStyles.primaryColor),
                    ),
                    keyboardType: TextInputType.emailAddress,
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
                    validator: (v) => v == null || v.isEmpty ? 'Enter your password' : null,
                  ),
                  AppStyles.spacingXXL,
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: _loading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: _login,
                            style: AppStyles.primaryButton,
                            child: const Text('Login', style: AppStyles.buttonText),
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