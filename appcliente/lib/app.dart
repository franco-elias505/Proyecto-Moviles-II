import 'package:flutter/material.dart';

import 'views/login_view.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFCF9F8);
    const accent = Color(0xFFFF385C);
    const onSurface = Color(0xFF1B1C1C);
    const secondary = Color(0xFF5D5F5F);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AirBNB Clone',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: surface,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: accent).copyWith(
          surface: Colors.white,
          primary: accent,
          secondary: const Color(0xFFFF385C),
          onSurface: onSurface,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 34,
            height: 1.05,
            fontWeight: FontWeight.w700,
            color: onSurface,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: onSurface,
          ),
          headlineSmall: TextStyle(
            fontSize: 18,
            height: 1.15,
            fontWeight: FontWeight.w600,
            color: onSurface,
          ),
          bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: secondary),
          bodyMedium: TextStyle(fontSize: 14, height: 1.4, color: secondary),
          labelLarge: TextStyle(
            fontSize: 12,
            height: 1.3,
            fontWeight: FontWeight.w600,
            color: secondary,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF7F7F7),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xFFFF385C), width: 1.5),
          ),
          hintStyle: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 16),
        ),
      ),
      home: const LoginView(),
    );
  }
}
