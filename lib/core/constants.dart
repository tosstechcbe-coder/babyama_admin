import 'package:flutter/material.dart';

/// 🩺 Babyama Brand Constants — Colors, Styles, and Gradients
class Brand {
  // 🎨 Core Color Palette
  static const Color primary = Color(0xFF7B61FF);     // Buttons, active icons
  static const Color secondary = Color(0xFFE9E4FF);   // Card backgrounds
  static const Color accent = Color(0xFFF8BBD0);      // Accent / hover states
  static const Color textPrimary = Color(0xFF2C2C2C); // Headings
  static const Color textSecondary = Color(0xFF6D6D6D); // Subtexts
  static const Color background = Color(0xFFFAFAFB);  // Page background
  static const Color success = Color(0xFF4CAF50);     // Positive metrics
  static const Color warning = Color(0xFFFFB300);     // Alerts / low stock
  static const Color error = Color(0xFFF44336);       // Failed / negative

  // 🌈 Sidebar Gradient
  static const Gradient sidebarGradient = LinearGradient(
    colors: [Color(0xFF7B61FF), Color(0xFFB29DFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // 💎 Card & Glass Effect
  static BoxDecoration glassCard = BoxDecoration(
    color: Colors.white.withOpacity(0.7),
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.06),
        blurRadius: 18,
        offset: const Offset(0, 8),
      ),
    ],
  );
}
