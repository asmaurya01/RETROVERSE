import 'package:flutter/material.dart';

const Color bgColor = Color(0xFF0A0A14);
const Color panelColor = Color(0xFF151526);
const Color consoleColor = Color(0xFF1D1D24);
const Color purpleColor = Color(0xFF9B63FF);
const Color cyanColor = Color(0xFF58DDF7);
const Color pinkColor = Color(0xFFFF6CA8);
const Color mutedColor = Color(0xFF9898B8);

class AppTheme {
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purpleColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      );
}
