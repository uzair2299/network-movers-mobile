import 'package:flutter/material.dart';

class AppTheme {
  // Royal Blue & Cyan Palette
  static const Color primaryColor = Color(0xFF2563EB); // Royal Blue
  static const Color secondaryColor = Color(0xFF00D2FF); // Bright Cyan
  static const Color accentColor = Color(0xFF06B6D4);
  
  static const Color scaffoldBackgroundColor = Color(0xFFF1F5F9);
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  
  // Soft Accents for compatibility
  static const Color softCyan = Color(0xFFE0F2FE);
  static const Color softPurple = Color(0xFFEEF2FF);
  static const Color softGreen = Color(0xFFF0FDF4);

  // Premium Dark Auth Theme Palette
  static const Color darkBgStart = Color(0xFF131C2E); // Deep Navy Slate
  static const Color darkBgEnd = Color(0xFF0A0E1A);   // Deep Obsidian
  static const Color darkInputBg = Color(0xFF1B2233);  // Sleek Dark Field Background
  static const Color darkInputBorder = Color(0xFF2B364C); // Muted Blue-Gray Border
  static const Color darkInputFocusedBorder = Color(0xFF5E72E4); // Indigo Highlight Border
  static const Color premiumIndigo = Color(0xFF5E72E4); // Ultra-premium Purple Blue
  static const Color premiumTextPrimary = Color(0xFFFFFFFF); // Clean White Text
  static const Color premiumTextSecondary = Color(0xFF7E8B9B); // Soft Steel Label

  // Premium Dark Gradient Background
  static const LinearGradient darkAuthGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      darkBgStart,
      darkBgEnd,
    ],
  );

  // Gradients matching the PPT template
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF2563EB),
      Color(0xFF6366F1),
      Color(0xFF00D2FF),
    ],
  );

  static const LinearGradient glassGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white70,
      Colors.white12,
    ],
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        secondary: secondaryColor,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 10,
        shadowColor: Colors.black.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        color: Colors.white,
      ),
    );
  }
}