import 'package:flutter/material.dart';

abstract class AppStyles {
  static const TextStyle splashTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.bold,
    color: Color(0xFF1B5E20), // Dark Forest Green matching the logo
    letterSpacing: 1.1,
  );
  static const TextStyle splashSubtitle = TextStyle(
    fontSize: 14,
    color: Color(0xFF2E7D32),
    fontWeight: FontWeight.w500,
  );
}
