import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import '../widgets/auth_header.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const AuthHeader(
            title: 'Welcome to Network Movers',
            imagePath: 'assets/images/network_movers.png',
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppButton(
                    text: 'Login',
                    onPressed: () => Navigator.pushNamed(context, '/login'),
                    color: AppTheme.primaryColor,
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    text: 'Sign up',
                    onPressed: () => Navigator.pushNamed(context, '/register'),
                    color: AppTheme.secondaryColor,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}