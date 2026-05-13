import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/presentation/widgets/auth_header.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const AuthHeader(
            title: 'Network Movers',
            imagePath: 'assets/images/icons_3d.png',
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'The Smartest Way to Move',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Book a move in seconds. Fast, secure, and fully insured services for your home or office.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const Spacer(),
                  AppButton(
                    text: 'Get Started',
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    icon: Icons.rocket_launch_rounded,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Browse Services First',
                      style: TextStyle(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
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