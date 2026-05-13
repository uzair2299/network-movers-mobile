import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/core/widgets/app_textfield.dart';
import '../widgets/auth_header.dart';
import '../widgets/social_login_buttons.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(title: 'Login', showLogo: false),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  const AppTextField(
                    hintText: 'Vicky gautam',
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 20),
                  const AppTextField(
                    hintText: '************',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    suffixIcon: Icon(Icons.remove_red_eye_outlined, color: Colors.grey),
                  ),
                  const SizedBox(height: 30),
                  AppButton(
                    text: 'Login',
                    onPressed: () => Navigator.pushReplacementNamed(context, '/dashboard'),
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(height: 15),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Forgot your password?',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    'or connect with',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  const SocialLoginButtons(),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have account? ",
                        style: TextStyle(color: Colors.grey),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/register'),
                        child: const Text(
                          'Sigh up', // Matching the typo in the design image "Sigh up"
                          style: TextStyle(
                            color: AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}