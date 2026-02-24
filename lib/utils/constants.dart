// ─────────────────────────────────────────────────────────────────────────────
// constants.dart – App-wide constants, colours, product & customer lists.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';

// ── Brand colours ──────────────────────────────────────────────────────────
class AppColors {
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color card = Color(0xFF2C2C2C);
  static const Color primary = Color(0xFF4CAF50); // green
  static const Color accent = Color(0xFFFFD600); // yellow
  static const Color danger = Color(0xFFEF5350); // red
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color sobeys = Color(0xFFE53935);
  static const Color costco = Color(0xFF1E88E5);
  static const Color pc = Color(0xFFFFA726);
}

// ── Font sizes (factory-friendly) ──────────────────────────────────────────
class AppFonts {
  static const double heading = 32;
  static const double subheading = 24;
  static const double body = 20;
  static const double button = 24;
  static const double weightDisplay = 56;
}

// ── Button sizes ───────────────────────────────────────────────────────────
class AppSizes {
  static const double buttonHeight = 80;
  static const double bigButtonHeight = 100;
  static const double cardPadding = 12;
  static const double borderRadius = 16;
}

// ── Customer list ──────────────────────────────────────────────────────────
class Customers {
  static const List<String> all = ['Sobeys', 'Costco', 'PC'];

  static Color colorFor(String name) {
    switch (name) {
      case 'Sobeys':
        return AppColors.sobeys;
      case 'Costco':
        return AppColors.costco;
      case 'PC':
        return AppColors.pc;
      default:
        return AppColors.primary;
    }
  }
}

// ── Product list ───────────────────────────────────────────────────────────
class Products {
  static const List<String> all = [
    'Boneless Breasts',
    'Bone-in Breasts',
    'Boneless Thighs',
    'Bone-in Thighs',
    'Tenders - PC',
    'Tenders - Sobeys',
    'Drumettes',
    'Wings',
  ];
}

// ── OCR / auto-log defaults ────────────────────────────────────────────────
class Defaults {
  /// How close two consecutive readings must be to count as "stable" (in kg).
  static const double weightTolerance = 0.02;

  /// Number of consecutive stable reads before we auto-log.
  static const int stableReadsRequired = 3;

  /// Milliseconds between OCR scans.
  static const int ocrIntervalMs = 2500;

  /// Default station name.
  static const String stationName = 'Station A';
}
