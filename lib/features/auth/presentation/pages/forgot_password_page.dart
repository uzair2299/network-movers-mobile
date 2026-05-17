import 'dart:async';
import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/presentation/widgets/premium_loader.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  // Step State Machine: 1 = Contact input, 3 = OTP verify, 4 = New password, 5 = Success
  int _currentStep = 1;
  bool _isLoading = false;

  // Step 1 - Contact Details
  final _contactController = TextEditingController();

  // Step 3 - OTP Verification
  final _otp1 = TextEditingController();
  final _otp2 = TextEditingController();
  final _otp3 = TextEditingController();
  final _otp4 = TextEditingController();
  final _focus1 = FocusNode();
  final _focus2 = FocusNode();
  final _focus3 = FocusNode();
  final _focus4 = FocusNode();
  
  Timer? _resendTimer;
  int _resendSecondsRemaining = 60;
  int _retryAttemptsRemaining = 3;
  Timer? _autoOtpTimer;

  // Step 4 - Reset Password
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _contactController.dispose();
    _otp1.dispose();
    _otp2.dispose();
    _otp3.dispose();
    _otp4.dispose();
    _focus1.dispose();
    _focus2.dispose();
    _focus3.dispose();
    _focus4.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _resendTimer?.cancel();
    _autoOtpTimer?.cancel();
    super.dispose();
  }

  // Starts the resend countdown timer
  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() {
      _resendSecondsRemaining = 60;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendSecondsRemaining > 0) {
        setState(() {
          _resendSecondsRemaining--;
        });
      } else {
        _resendTimer?.cancel();
      }
    });
  }

  // Step 2 & OTP Dispatch Simulation
  void _handleSendVerification() async {
    final contact = _contactController.text.trim();
    if (contact.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an email address or mobile number.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate OTP generation and dispatching (Step 2)
    await Future.delayed(const Duration(milliseconds: 1600));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _currentStep = 3; // Advance to Step 3
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('A verification code has been sent to your registered contact information.'),
        backgroundColor: AppTheme.premiumIndigo,
        behavior: SnackBarBehavior.floating,
      ),
    );

    _startResendTimer();

    // Step 3 Feature - Auto OTP Detection simulation
    _autoOtpTimer?.cancel();
    _autoOtpTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _currentStep == 3 && _otp1.text.isEmpty) {
        setState(() {
          _otp1.text = '1';
          _otp2.text = '2';
          _otp3.text = '3';
          _otp4.text = '4';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Verification code auto-detected successfully.'),
            backgroundColor: Color(0xFF0D9488), // Teal success spot
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  // Step 3 - Verify OTP Code
  void _handleVerifyOtp() {
    final code = '${_otp1.text}${_otp2.text}${_otp3.text}${_otp4.text}';
    if (code.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the full 4-digit code.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Correct simulation code is "1234"
    if (code == '1234') {
      setState(() {
        _currentStep = 4; // Advance to Step 4
      });
    } else {
      setState(() {
        _retryAttemptsRemaining--;
      });

      if (_retryAttemptsRemaining <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Too many incorrect attempts. Please request a new code.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        // Reset code entries and step back
        setState(() {
          _otp1.clear();
          _otp2.clear();
          _otp3.clear();
          _otp4.clear();
          _retryAttemptsRemaining = 3;
          _currentStep = 1;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invalid code. $_retryAttemptsRemaining attempts remaining.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Step 4 - Password resetting with rule compliance checks
  bool _doesPasswordComply(String password) {
    if (password.length < 8) return false;
    if (!password.contains(RegExp(r'[A-Z]'))) return false;
    if (!password.contains(RegExp(r'[a-z]'))) return false;
    if (!password.contains(RegExp(r'[0-9]'))) return false;
    if (!password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) return false;
    return true;
  }

  void _handleResetPassword() async {
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (!_doesPasswordComply(newPassword)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your password does not satisfy the security rules.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (newPassword != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Simulate database secure write
    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _currentStep = 5; // Step 5 - Success Screen
    });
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

            // Dynamic digital Plexus Network animation background
            const Positioned.fill(
              child: PlexusBackgroundWidget(),
            ),

            // Glowing radial spotlight in top right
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

            // Main scrollable views based on steps
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 30),

                      // Navigation Back header
                      if (_currentStep < 5)
                        GestureDetector(
                          onTap: () {
                            if (_currentStep == 1) {
                              Navigator.pop(context);
                            } else if (_currentStep == 3) {
                              setState(() => _currentStep = 1);
                            } else if (_currentStep == 4) {
                              setState(() => _currentStep = 3);
                            }
                          },
                          child: Container(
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

                      const SizedBox(height: 20),

                      // Steps Visual Switcher
                      if (_currentStep == 1) _buildStep1()
                      else if (_currentStep == 3) _buildStep3()
                      else if (_currentStep == 4) _buildStep4()
                      else if (_currentStep == 5) _buildStep5(),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),

            // Custom Double Sweep spinner on simulated load
            if (_isLoading)
              PremiumLoaderOverlay(
                message: _currentStep == 1 ? 'Sending Code...' : 'Updating Password...',
              ),
          ],
        ),
      ),
    );
  }

  // STEP 1 - Requesting Email/Mobile
  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RECOVERY',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Forgot Password',
          style: TextStyle(
            color: AppTheme.premiumTextPrimary,
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.0,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Enter your registered email address or mobile number to receive a verification code.',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 36),
        _buildInputFieldLabel('Email or Mobile Number'),
        const SizedBox(height: 8),
        TextField(
          controller: _contactController,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: _buildInputDecoration(
            hintText: 'Enter your email or phone',
            prefixIcon: Icons.alternate_email_rounded,
          ),
        ),
        const SizedBox(height: 40),
        AppButton(
          text: 'Continue',
          color: AppTheme.premiumIndigo,
          gradientColors: const [
            AppTheme.premiumIndigo,
            Color(0xFF4C51BF),
          ],
          onPressed: _handleSendVerification,
        ),
      ],
    );
  }

  // STEP 3 - OTP Pin Input & Verify
  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'VERIFICATION',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Enter OTP Code',
          style: TextStyle(
            color: AppTheme.premiumTextPrimary,
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.0,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Enter the verification code sent to your email or mobile number.',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 36),

        // OTP inputs row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildOtpBox(_otp1, _focus1, _focus2, null),
            _buildOtpBox(_otp2, _focus2, _focus3, _focus1),
            _buildOtpBox(_otp3, _focus3, _focus4, _focus2),
            _buildOtpBox(_otp4, _focus4, null, _focus3),
          ],
        ),

        const SizedBox(height: 24),

        // Resend Timer Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Attempts remaining: $_retryAttemptsRemaining',
              style: TextStyle(
                color: _retryAttemptsRemaining < 3 ? Colors.redAccent : AppTheme.premiumTextSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            _resendSecondsRemaining > 0
                ? Text(
                    'Resend OTP in ${_resendSecondsRemaining}s',
                    style: const TextStyle(
                      color: AppTheme.premiumTextSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      _startResendTimer();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('A fresh verification code has been dispatched.'),
                          backgroundColor: AppTheme.premiumIndigo,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text(
                      'Resend Code',
                      style: TextStyle(
                        color: AppTheme.premiumIndigo,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
          ],
        ),

        const SizedBox(height: 48),

        AppButton(
          text: 'Verify Code',
          color: AppTheme.premiumIndigo,
          gradientColors: const [
            AppTheme.premiumIndigo,
            Color(0xFF4C51BF),
          ],
          onPressed: _handleVerifyOtp,
        ),
      ],
    );
  }

  // STEP 4 - Create New Password
  Widget _buildStep4() {
    final password = _newPasswordController.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SECURITY',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Create New Password',
          style: TextStyle(
            color: AppTheme.premiumTextPrimary,
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.0,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Create a new password for your account.',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 28),

        _buildInputFieldLabel('New Password'),
        const SizedBox(height: 8),
        TextField(
          controller: _newPasswordController,
          obscureText: _obscureNewPassword,
          onChanged: (text) => setState(() {}),
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: _buildInputDecoration(
            hintText: 'Enter new secure password',
            prefixIcon: Icons.lock_outline_rounded,
          ).copyWith(
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscureNewPassword = !_obscureNewPassword),
              icon: Icon(
                _obscureNewPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: AppTheme.premiumTextSecondary,
                size: 20,
              ),
            ),
          ),
        ),

        const SizedBox(height: 16),

        _buildInputFieldLabel('Confirm Password'),
        const SizedBox(height: 8),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: _buildInputDecoration(
            hintText: 'Confirm new secure password',
            prefixIcon: Icons.lock_outline_rounded,
          ).copyWith(
            suffixIcon: IconButton(
              onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                color: AppTheme.premiumTextSecondary,
                size: 20,
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Real-time compliance rules indicators
        const Text(
          'PASSWORD RULES',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 12),
        _buildRuleIndicator('Minimum 8 characters', password.length >= 8),
        _buildRuleIndicator('At least 1 uppercase letter', password.contains(RegExp(r'[A-Z]'))),
        _buildRuleIndicator('At least 1 lowercase letter', password.contains(RegExp(r'[a-z]'))),
        _buildRuleIndicator('At least 1 number', password.contains(RegExp(r'[0-9]'))),
        _buildRuleIndicator('At least 1 special character', password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))),

        const SizedBox(height: 40),

        AppButton(
          text: 'Reset Password',
          color: AppTheme.premiumIndigo,
          gradientColors: const [
            AppTheme.premiumIndigo,
            Color(0xFF4C51BF),
          ],
          onPressed: _handleResetPassword,
        ),
      ],
    );
  }

  // STEP 5 - Success Overlay Screen
  Widget _buildStep5() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 40),
          // Giant glowing circular checkmark container
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0D9488).withOpacity(0.12),
              border: Border.all(color: const Color(0xFF0D9488).withOpacity(0.4), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0D9488).withOpacity(0.2),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.check_circle_outline_rounded,
              color: Color(0xFF0D9488),
              size: 56,
            ),
          ),

          const SizedBox(height: 36),

          const Text(
            'SUCCESS',
            style: TextStyle(
              color: Color(0xFF0D9488),
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 3.0,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Password Reset!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.premiumTextPrimary,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 16),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: Text(
              'Your password has been successfully reset. You can now securely sign in to your account.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.premiumTextSecondary,
                fontSize: 14.5,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 48),

          AppButton(
            text: 'Back to Login',
            color: AppTheme.premiumIndigo,
            gradientColors: const [
              AppTheme.premiumIndigo,
              Color(0xFF4C51BF),
            ],
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // Helper helper to draw a frosted numeric OTP input field
  Widget _buildOtpBox(
    TextEditingController controller,
    FocusNode currentFocus,
    FocusNode? nextFocus,
    FocusNode? previousFocus,
  ) {
    return SizedBox(
      width: 62,
      height: 64,
      child: TextField(
        controller: controller,
        focusNode: currentFocus,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        keyboardType: TextInputType.number,
        maxLength: 1,
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppTheme.darkInputBg.withOpacity(0.55),
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.darkInputBorder, width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.premiumIndigo, width: 1.8),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty) {
            if (nextFocus != null) {
              nextFocus.requestFocus();
            } else {
              currentFocus.unfocus();
            }
          } else {
            if (previousFocus != null) {
              previousFocus.requestFocus();
            }
          }
        },
      ),
    );
  }

  // Helper helper to draw compliance indicators
  Widget _buildRuleIndicator(String ruleText, bool satisfied) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            satisfied ? Icons.check_circle_rounded : Icons.radio_button_off_rounded,
            color: satisfied ? const Color(0xFF0D9488) : AppTheme.premiumTextSecondary.withOpacity(0.5),
            size: 16,
          ),
          const SizedBox(width: 10),
          Text(
            ruleText,
            style: TextStyle(
              color: satisfied ? Colors.white : AppTheme.premiumTextSecondary,
              fontSize: 13,
              fontWeight: satisfied ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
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