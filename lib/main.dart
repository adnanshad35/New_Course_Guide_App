import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_page.dart'; // 👈 Start with HomePage instead of AuthPage

// Your Supabase credentials
const supabaseUrl = 'https://hqcksqxbslxvyrcxqxvq.supabase.co';
const supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhxY2tzcXhic2x4dnlyY3hxeHZxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTcxNjA0MDgsImV4cCI6MjA3MjczNjQwOH0.J2ZqPLN9tUPtZQ5yn5-kwMqiUCwfAoU1sXdKuTB7o3M';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Course Guide',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: const HomePage(), 
    );
  }
}
