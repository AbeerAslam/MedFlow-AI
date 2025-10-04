import 'package:flutter/material.dart';

final ThemeData medFlowDarkTheme = ThemeData.dark().copyWith(
  scaffoldBackgroundColor: const Color(0xFF0A0F1A), // deep navy
  primaryColor: const Color(0xFF00B5A4),            // teal accent
  canvasColor: const Color(0xFF101828),
  cardColor: const Color(0xFF1A2238),               // dark but slightly raised look
  dialogBackgroundColor: const Color(0xFF1A2238),
  dividerColor: Colors.white12,
  iconTheme: const IconThemeData(color: Colors.white70),
  textTheme: const TextTheme(
    bodyLarge: TextStyle(color: Colors.white),
    bodyMedium: TextStyle(color: Color(0xFFCCCCCC)),
    titleLarge: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.bold,
      fontSize: 22,
    ),
    titleMedium: TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w600,
      fontSize: 18,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF00B5A4), // teal
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ),
  ),
  drawerTheme: const DrawerThemeData(
    backgroundColor: Color(0xFF121B2A), // sidebar color
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF101828),
    iconTheme: IconThemeData(color: Colors.white),
    titleTextStyle: TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),
);
