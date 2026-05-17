import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/presentation/widgets/premium_logo_painter.dart';
import 'package:network_mover/features/auth/presentation/widgets/premium_loader.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailController = TextEditingController();
  bool _submitted = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _handleResetPassword() async {
    if (_emailController.text.isNotEmpty) {
      setState(() {
        _isLoading = true;
      });

      // Simulate secure transmission of dynamic recovery links
      await Future.delayed(const Duration(milliseconds: 1600));

      if (!mounted) return;

      setState(() {
        _submitted = true;
        _isLoading = false;
      });

      // Simulate sending password reset email
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password reset instructions sent to ${_emailController.text}'),
          backgroundColor: AppTheme.premiumIndigo,
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.darkAuthGradient,
        ),
        child: Stack(
          children: [
            // High-resolution premium background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/auth_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // Dark translucent overlay to ensure absolute readability and high-contrast
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.72),
              ),
            ),
            // Ambient glow effect in top right
            Positioned(
              top: -80,
              right: -80,
              width: 320,
              height: 320,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.premiumIndigo.withOpacity(0.25),
                      AppTheme.premiumIndigo.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Premium Chevron Monogram Logo in Top Right
            const Positioned(
              top: 50,
              right: 10,
              child: PremiumLogoWidget(size: 200),
            ),

            // Main Content Layout
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 70),

                      // Back Button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 24),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.darkInputBg,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.darkInputBorder, width: 1),
                          ),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Heading Pair
                      const Text(
                        'DON\'T WORRY',
                        style: TextStyle(
                          color: AppTheme.premiumTextSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Did you forget\nyour password?',
                        style: TextStyle(
                          color: AppTheme.premiumTextPrimary,
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                          letterSpacing: -1.0,
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Helper Instructions
                      const Text(
                        'Please enter your registered email address below. We will send you instructions to reset your password.',
                        style: TextStyle(
                          color: AppTheme.premiumTextSecondary,
                          fontSize: 14,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 36),

                      // Email Field
                      _buildInputFieldLabel('Email'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        keyboardType: TextInputType.emailAddress,
                        decoration: _buildInputDecoration(
                          hintText: 'Enter your email address',
                          prefixIcon: Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Action Button
                      AppButton(
                        text: _submitted ? 'Instructions Sent' : 'Reset Password',
                        color: AppTheme.premiumIndigo,
                        gradientColors: const [
                          AppTheme.premiumIndigo,
                          Color(0xFF4C51BF),
                        ],
                        onPressed: _handleResetPassword,
                        isLoading: _isLoading,
                      ),

                      const SizedBox(height: 36),

                      // Back to login switch
                      Center(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: RichText(
                            text: const TextSpan(
                              text: 'Remember your password? ',
                              style: TextStyle(
                                color: AppTheme.premiumTextSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Log In',
                                  style: TextStyle(
                                    color: AppTheme.premiumIndigo,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
            
            // Premium full-page glassmorphism loading overlay
            if (_isLoading)
              const PremiumLoaderOverlay(
                message: 'Sending Request',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: AppTheme.premiumTextSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      filled: true,
      fillColor: AppTheme.darkInputBg,
      hintText: hintText,
      hintStyle: const TextStyle(
        color: AppTheme.premiumTextSecondary,
        fontSize: 14,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Icon(prefixIcon, color: Colors.white, size: 20),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.darkInputBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.darkInputFocusedBorder, width: 1.5),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.darkInputBorder, width: 1.2),
      ),
    );
  }
}