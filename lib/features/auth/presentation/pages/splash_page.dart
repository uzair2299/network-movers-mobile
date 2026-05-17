import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/features/auth/presentation/widgets/premium_logo_painter.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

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
            // Ambient glow effect in top right
            Positioned(
              top: -100,
              right: -100,
              width: 380,
              height: 380,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.premiumIndigo.withOpacity(0.3),
                      AppTheme.premiumIndigo.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Ambient glow effect in center left
            Positioned(
              top: size.height * 0.3,
              left: -120,
              width: 320,
              height: 320,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF00ADEF).withOpacity(0.15),
                      const Color(0xFF00ADEF).withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),

            // Main layout structure
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),

                    // Small uppercase brand tag
                    const Text(
                      'NETWORK MOVERS',
                      style: TextStyle(
                        color: AppTheme.premiumTextSecondary,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.5,
                      ),
                    ),

                    const SizedBox(height: 50),

                    // Central glowing visual - Large brand logo
                    Expanded(
                      child: Center(
                        child: Hero(
                          tag: 'auth_logo',
                          child: PremiumLogoWidget(size: size.width * 0.65),
                        ),
                      ),
                    ),

                    // Welcome Text Content
                    const Text(
                      'WELCOME',
                      style: TextStyle(
                        color: AppTheme.premiumTextSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'A smarter way to move.',
                      style: TextStyle(
                        color: AppTheme.premiumTextPrimary,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.2,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Seamless relocation services designed for comfort, speed, and peace of mind.',
                      style: TextStyle(
                        color: AppTheme.premiumTextSecondary,
                        fontSize: 15,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Bottom Navigation Capsule
                    Container(
                      height: 68,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.darkInputBg.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(34),
                        border: Border.all(
                          color: AppTheme.darkInputBorder.withOpacity(0.5),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Sign In Button (Left option)
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pushNamed(context, '/login'),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 18),
                              ),
                              child: const Text(
                                'Sign in',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),

                          // Active Sign Up Button (Right option)
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Navigator.pushNamed(context, '/register'),
                              child: Container(
                                margin: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Colors.white,
                                      Color(0xFFE2E8F0),
                                    ],
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                  ),
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.15),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Text(
                                    'Sign up',
                                    style: TextStyle(
                                      color: Color(0xFF0F172A),
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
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