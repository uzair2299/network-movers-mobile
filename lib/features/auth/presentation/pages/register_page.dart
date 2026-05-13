import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/core/widgets/app_textfield.dart';
import '../widgets/auth_header.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool _agreeToTerms = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(title: 'Login', showLogo: false), // Matching the image's "Login" title even on Register page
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
                    hintText: 'dzignex@gmail.com',
                    prefixIcon: Icons.email_outlined,
                  ),
                  const SizedBox(height: 20),
                  const AppTextField(
                    hintText: '************',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    suffixIcon: Icon(Icons.remove_red_eye_outlined, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  const AppTextField(
                    hintText: '************',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    suffixIcon: Icon(Icons.check_circle, color: Colors.green),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Checkbox(
                        value: _agreeToTerms,
                        onChanged: (value) => setState(() => _agreeToTerms = value ?? false),
                        activeColor: AppTheme.secondaryColor,
                      ),
                      const Text(
                        'I agree with Terms and Privacy',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    text: 'Sign up',
                    onPressed: () {},
                    color: AppTheme.secondaryColor,
                  ),
                  const SizedBox(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Already have an account? ",
                        style: TextStyle(color: Colors.grey),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/login'),
                        child: const Text(
                          'Login',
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