import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'screens/home_screen.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await StorageService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color background = Color(0xFFF7F3EE);
  static const Color darkText = Color(0xFF292522);
  static const Color primary = Color(0xFF8C6A5D);
  static const Color secondary = Color(0xFFD8C3B5);
  static const Color card = Color(0xFFFFFCF8);
  static const Color success = Color(0xFF71816A);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Le Mie Liste',

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,

        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
          surface: card,
        ),

        fontFamily: 'Arial',

        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: darkText,
          elevation: 0,
          centerTitle: true,
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 4,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide.none,
          ),
        ),

        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            color: darkText,
            fontSize: 32,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
          bodyLarge: TextStyle(color: darkText, fontSize: 16),
          bodyMedium: TextStyle(color: Color(0xFF756B65), fontSize: 14),
        ),
      ),

      home: const HomeScreen(),
    );
  }
}
