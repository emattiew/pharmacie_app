import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';

void main() {
  runApp(const PharmacieApp());
}

class PharmacieApp extends StatefulWidget {
  const PharmacieApp({super.key});

  static _PharmacieAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_PharmacieAppState>()!;

  @override
  State<PharmacieApp> createState() => _PharmacieAppState();
}

class _PharmacieAppState extends State<PharmacieApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme(bool isDark) {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestion Pharmacie',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: const LoginScreen(),
    );
  }
}
