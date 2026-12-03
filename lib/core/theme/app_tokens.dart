import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF9251D7);
  static const accent = Color(0xFFB57BEE);
  static const success = Color(0xFF2E9D62);
  static const warning = Color(0xFFFFA726);
  static const danger = Color(0xFFD32F2F);
  static const surfaceLight = Color(0xFFF9F7FB);
  static const textLight = Color(0xFF25212A);
  static const muted = Color(0xFF757575);
}

abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

abstract final class AppRadius {
  static const sm = 12.0;
  static const md = 15.0;
  static const lg = 18.0;
  static const xl = 20.0;
}
