import 'package:flutter/material.dart';
import 'category_page.dart';
import 'login_page.dart';
import 'app_styles.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppStyles.primaryColor,
              AppStyles.secondaryColor,
              Colors.white,
            ],
            stops: const [0.0, 0.4, 0.4],
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.only(top: 60, bottom: 20),
              child: Column(
                children: [
                  Icon(Icons.school_outlined, size: 70, color: Colors.white),
                  AppStyles.spacingL,
                  const Text('Course Guide', style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white
                  )),
                  AppStyles.spacingS,
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 30),
                    child: Text(
                      'Your digital classroom companion for students and teachers',
                      style: TextStyle(fontSize: 16, color: Colors.white70, height: 1.4),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(25, 30, 25, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Get Started', style: AppStyles.titleMedium),
                    AppStyles.spacingXS,
                    Text('Sign in to access your courses or create a new account',
                        style: AppStyles.bodyMediumGrey),
                    AppStyles.spacingXL,
                    
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () => Navigator.push(context, 
                            MaterialPageRoute(builder: (_) => const LoginPage())),
                        style: AppStyles.primaryButton,
                        child: const Text('Login', style: AppStyles.buttonText),
                      ),
                    ),
                    AppStyles.spacingM,
                    
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: OutlinedButton(
                        onPressed: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CategoryPage())),
                        style: AppStyles.outlinedButton,
                        child: Text('Register', 
                            style: AppStyles.buttonText.copyWith(
                              color: AppStyles.primaryColor
                            )),
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}