import 'package:flutter/material.dart';

class AppColors {
  // iOS System Colors (Primary Brand Accent)
  static const Color primary = Color(0xFFAF52DE); // iOS System Purple
  static const Color secondary = Color(0xFF30D158); // iOS System Green
  static const Color accent = Color(0xFFFF453A); // iOS System Red

  // Dark Mode colors (Inspired by Apple Activity/Fitness dark aesthetics)
  static const Color darkBackground = Color(0xFF000000); // True Black for OLED depth
  static const Color darkSurface = Color(0xFF1C1C1E); // iOS System Gray 6 (Elevated dark card background)
  static const Color darkBorder = Color(0xFF2C2C2E); // iOS System Gray 5
  static const Color darkTextPrimary = Color(0xFFFFFFFF);
  static const Color darkTextSecondary = Color(0xFF8E8E93); // iOS System Gray

  // Light Mode colors (Inspired by iOS settings light aesthetics)
  static const Color lightBackground = Color(0xFFF2F2F7); // iOS System Gray 6 Light background
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE5E5EA); // iOS System Gray 4
  static const Color lightTextPrimary = Color(0xFF000000);
  static const Color lightTextSecondary = Color(0xFF8E8E93);

  // Vibrant iOS style Habit Colors Palette (Activity Ring Colors)
  static const List<Color> habitColors = [
    Color(0xFFFF2D55), // Activity Ring Red / Rose
    Color(0xFF30D158), // Green
    Color(0xFF007AFF), // Blue
    Color(0xFFFF9500), // Orange
    Color(0xFFAF52DE), // Purple
    Color(0xFFFFCC00), // Yellow
    Color(0xFF5AC8FA), // Cyan
  ];

  static const List<String> habitColorNames = [
    'Red',
    'Green',
    'Blue',
    'Orange',
    'Purple',
    'Yellow',
    'Cyan',
  ];
}
