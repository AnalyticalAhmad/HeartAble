import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFFE91E63);       // Pink / Magenta
  static const Color secondary = Color(0xFFFF8A80);     // Peach / Coral
  
  // Background & Surface
  static const Color background = Color(0xFFFAF9F6);    // Off-white / Cream
  static const Color cardBackground = Colors.white;
  static const Color inputBackground = Color(0xFFF5F5F7);
  
  // Text Colors
  static const Color textPrimary = Color(0xFF2D2D2D);   // Charcoal
  static const Color textSecondary = Color(0xFF757575); // Medium Gray
  static const Color textLight = Colors.white;
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF8A80), Color(0xFFE91E63)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient placeholderGradient = LinearGradient(
    colors: [Color(0xFFFFCC80), Color(0xFFFFAB91)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Ability Tag Colors
  // Physical / Wheelchair
  static const Color physicalBg = Color(0xFFEDE7F6);
  static const Color physicalText = Color(0xFF5E35B1);
  
  // Hearing
  static const Color hearingBg = Color(0xFFE0F2F1);
  static const Color hearingText = Color(0xFF00796B);
  
  // Visual
  static const Color visualBg = Color(0xFFE3F2FD);
  static const Color visualText = Color(0xFF1565C0);
  
  // Other tags
  static const Color generalTagBg = Color(0xFFECEFF1);
  static const Color generalTagText = Color(0xFF455A64);

  // Status Colors
  static const Color verifiedBg = Color(0xFFE8F5E9);
  static const Color verifiedText = Color(0xFF2E7D32);
  
  static const Color pendingBg = Color(0xFFFFF3E0);
  static const Color pendingText = Color(0xFFE65100);
  
  static const Color rejectedBg = Color(0xFFFFEBEE);
  static const Color rejectedText = Color(0xFFC62828);
}
