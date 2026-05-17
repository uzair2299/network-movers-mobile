import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/presentation/widgets/premium_logo_painter.dart';
import 'package:network_mover/features/auth/presentation/widgets/premium_loader.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _emailController = TextEditingController(text: 'canandoe@gmail.c');
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController(text: '123456');
  bool _obscurePassword = true;
  bool _acceptTerms = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignUp() async {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the Terms & Conditions to proceed.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate registration processing and encryption
    await Future.delayed(const Duration(milliseconds: 1600));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });
    Navigator.pushReplacementNamed(context, '/dashboard');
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

                      // Back Button (Returns to Login Page)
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
                        'HELLO',
                        style: TextStyle(
                          color: AppTheme.premiumTextSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Sign Up Now',
                        style: TextStyle(
                          color: AppTheme.premiumTextPrimary,
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1.0,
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
                          hintText: 'Enter your email',
                          prefixIcon: Icons.email_outlined,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Phone Field
                      _buildInputFieldLabel('Phone'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        keyboardType: TextInputType.phone,
                        decoration: _buildInputDecoration(
                          hintText: 'Please enter your phone number',
                          prefixIcon: Icons.phone_android_rounded,
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Password Field
                      _buildInputFieldLabel('Password'),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: _buildInputDecoration(
                          hintText: 'Please enter a password',
                          prefixIcon: Icons.lock_outline_rounded,
                          suffixIcon: GestureDetector(
                            onTap: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            child: Icon(
                              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              color: AppTheme.premiumTextSecondary,
                              size: 20,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Terms and Conditions Link Checkbox Row
                      _buildTermsCheckboxRow(),

                      const SizedBox(height: 40),

                      // Action Button
                      AppButton(
                        text: 'Sign Up',
                        color: AppTheme.premiumIndigo,
                        gradientColors: const [
                          AppTheme.premiumIndigo,
                          Color(0xFF4C51BF),
                        ],
                        onPressed: _handleSignUp,
                        isLoading: _isLoading,
                      ),

                      const SizedBox(height: 36),

                      // Sign In Switch
                      Center(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: RichText(
                            text: const TextSpan(
                              text: 'Already have an account? ',
                              style: TextStyle(
                                color: AppTheme.premiumTextSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Sign in',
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
                message: 'Creating Account',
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

  Widget _buildTermsCheckboxRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Checkbox(
            value: _acceptTerms,
            activeColor: AppTheme.premiumIndigo,
            checkColor: Colors.white,
            side: const BorderSide(color: AppTheme.darkInputBorder, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            onChanged: (val) {
              setState(() {
                _acceptTerms = val ?? false;
              });
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () async {
              // Navigate to terms page. If accepted, return true
              final accepted = await Navigator.pushNamed(context, '/terms');
              if (accepted == true) {
                setState(() {
                  _acceptTerms = true;
                });
              }
            },
            child: RichText(
              text: const TextSpan(
                text: 'I agree to the ',
                style: TextStyle(
                  color: AppTheme.premiumTextSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(
                    text: 'Terms & Conditions',
                    style: TextStyle(
                      color: AppTheme.premiumIndigo,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  TextSpan(
                    text: ' and Privacy Policy.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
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
      suffixIcon: suffixIcon != null
          ? Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: suffixIcon,
            )
          : null,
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