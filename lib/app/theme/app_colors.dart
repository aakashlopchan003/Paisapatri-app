import 'package:flutter/material.dart';

/// Named colours from docs/design-system.md.
/// Widgets use these names so a hex code never appears in a screen.
class AppColors {
  static const brandPrimary = Color(0xFF1A6C56);
  static const brandWordmark = Color(0xFF105745);

  /// Bright green for shapes and icons only, never for text (2.8:1 on white).
  static const accent = Color(0xFF02B152);
  static const mint = Color(0xFFEEFFED);
  static const cream = Color(0xFFFCFBF7);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF121212);
  static const textSecondary = Color(0xFF5F6B66);
  static const divider = Color(0xFFE4E4E4);
  static const review = Color(0xFFB26A00);
  static const income = Color(0xFF0B7A3B);
  static const expense = Color(0xFFC62828);
}
