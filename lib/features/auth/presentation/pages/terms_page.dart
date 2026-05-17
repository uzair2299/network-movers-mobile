import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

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

            // Ambient glowing radial spotlight
            Positioned(
              top: -60,
              right: -60,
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

            // Main scrollable content
            SafeArea(
              child: Column(
                children: [
                  // App Bar / Top Navigation header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.darkInputBg,
                            padding: const EdgeInsets.all(12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const Expanded(
                          child: Text(
                            'TERMS & CONDITIONS',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // Balancing back button spacer
                      ],
                    ),
                  ),

                  // Brand Tag label
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'NETWORK MOVERS CONSENT',
                      style: TextStyle(
                        color: AppTheme.premiumTextSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3.0,
                      ),
                    ),
                  ),

                  // Main Frosted Scrollable Card
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.darkInputBg.withOpacity(0.68),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppTheme.darkInputBorder.withOpacity(0.4),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionTitle('1. Terms & Conditions Consent for Sign Up'),
                              _buildBodyText(
                                  'By creating an account, you agree to our Terms & Conditions, Privacy Policy, and consent to receive service-related communications from the platform.'),
                              
                              _buildSectionTitle('2. Information Accuracy'),
                              _buildBodyText(
                                  'You confirm that the information provided during registration is accurate and up to date. You are responsible for maintaining the confidentiality of your account credentials and for all activities conducted through your account.'),
                              
                              _buildSectionTitle('3. Service Platform Connection'),
                              _buildBodyText(
                                  'Our moving platform connects customers with moving professionals and transportation providers. Service availability, pricing, schedules, and delivery times may vary depending on location, traffic conditions, weather, and operational circumstances.'),
                              
                              _buildSectionTitle('4. Acceptable Platform Use'),
                              _buildBodyText(
                                  'Users agree not to misuse the platform, engage in fraudulent activity, provide false bookings, upload harmful content, or violate applicable laws and regulations.'),
                              
                              _buildSectionTitle('5. Payments, Fees & Charges'),
                              _buildBodyText(
                                  'Payments processed through the platform may include service fees, taxes, cancellation charges, or additional costs related to moving requirements. All charges will be displayed before booking confirmation where applicable.'),
                              
                              _buildSectionTitle('6. Limits of Liability'),
                              _buildBodyText(
                                  'While we strive to ensure safe and reliable moving services, the platform is not liable for delays, damages, losses, or interruptions caused by circumstances beyond reasonable control, including accidents, weather conditions, road closures, or third-party service failures.'),
                              
                              _buildSectionTitle('7. Restricted & Hazardous Shipments'),
                              _buildBodyText(
                                  'Users must ensure that prohibited, illegal, hazardous, or restricted items are not included in shipments or moving requests.'),
                              
                              _buildSectionTitle('8. Suspension & Termination'),
                              _buildBodyText(
                                  'We reserve the right to suspend or terminate accounts that violate platform policies, misuse services, or engage in suspicious activities.'),
                              
                              const SizedBox(height: 24),
                              const Divider(color: AppTheme.darkInputBorder, height: 1),
                              const SizedBox(height: 20),
                              
                              _buildBodyText(
                                  'By continuing, you acknowledge that you have read, understood, and agreed to these Terms & Conditions and our Privacy Policy.',
                                  isItalic: true,
                                  color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom Action Button
                  Padding(
                    padding: const EdgeInsets.only(left: 20.0, right: 20.0, bottom: 24.0, top: 8.0),
                    child: AppButton(
                      text: 'I Agree & Continue',
                      color: AppTheme.premiumIndigo,
                      gradientColors: const [
                        AppTheme.premiumIndigo,
                        Color(0xFF4C51BF),
                      ],
                      onPressed: () {
                        // Close screen and return true to indicate user's consent
                        Navigator.pop(context, true);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0, bottom: 8.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.premiumIndigo,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildBodyText(String text, {bool isItalic = false, Color? color}) {
    return Text(
      text,
      style: TextStyle(
        color: color ?? AppTheme.premiumTextSecondary,
        fontSize: 13.5,
        height: 1.55,
        fontWeight: FontWeight.w500,
        fontStyle: isItalic ? FontStyle.italic : FontStyle.normal,
      ),
    );
  }
}
