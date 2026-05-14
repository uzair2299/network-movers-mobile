import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/glass_container.dart';

class AuthHeader extends StatelessWidget {
  final String? title;
  final bool showLogo;
  final String? imagePath;

  const AuthHeader({
    super.key,
    this.title,
    this.showLogo = true,
    this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background with Royal Blue Gradient and Circles
        Container(
          height: MediaQuery.of(context).size.height * 0.45,
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
          ),
          child: Stack(
            children: [
              Positioned(
                top: -50,
                left: -50,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Positioned(
                bottom: -20,
                right: -20,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Glassmorphism Content Card
        Positioned.fill(
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GlassContainer(
                  borderRadius: 32,
                  blur: 20,
                  opacity: 0.15,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (imagePath != null)
                        _buildImage()
                      else if (showLogo)
                        const Icon(
                          Icons.local_shipping_rounded,
                          size: 60,
                          color: Colors.white,
                        ),
                      
                      if (title != null) ...[
                        const SizedBox(height: 20),
                        Text(
                          title!.toUpperCase(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            shadows: [
                              Shadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 10),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage() {
    return imagePath!.endsWith('.svg')
        ? SvgPicture.asset(
            imagePath!,
            height: 150,
            fit: BoxFit.contain,
          )
        : Image.asset(
            imagePath!,
            height: 150,
            fit: BoxFit.contain,
          );
  }
}