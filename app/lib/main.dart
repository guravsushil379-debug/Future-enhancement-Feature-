import 'package:flutter/material.dart';
import 'ai_bill_splitter_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI bill spliting',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF050810),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          onPrimary: Color(0xFF050810),
          secondary: Color(0xFF7C3AED),
          onSecondary: Colors.white,
          surface: Color(0xFF0D1117),
          onSurface: Colors.white,
          surfaceContainerHighest: Color(0xFF161B22),
          surfaceContainerLow: Color(0xFF0D1117),
          outlineVariant: Color(0xFF30363D),
          tertiary: Color(0xFF7C3AED),
          tertiaryContainer: Color(0xFF7C3AED),
          onTertiaryContainer: Colors.white,
          error: Color(0xFFFF4C4C),
          errorContainer: Color(0xFF3C0000),
          primaryContainer: Color(0xFF00E5FF),
          onPrimaryContainer: Color(0xFF050810),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF050810),
          foregroundColor: Color(0xFF00E5FF),
          elevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF00E5FF),
            letterSpacing: 1.2,
          ),
        ),
        useMaterial3: true,
      ),
      home: AiBillSplitterScreen(),
    );
  }
}
