import 'package:flutter/material.dart';
import 'package:app_todosporum/home_page.dart';
import 'package:app_todosporum/auth_pages.dart';
import 'package:app_todosporum/app_bottom_nav.dart';
import 'package:app_todosporum/aprenda_sobre_page.dart';
import 'package:app_todosporum/forum_page.dart';
import 'package:app_todosporum/minhas_postagens_page.dart';
import 'package:app_todosporum/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todos Por Um',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFEAF3F5),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A6D8E),
          primary: const Color(0xFF0A6D8E),
          secondary: const Color(0xFFF28A2F),
          surface: const Color(0xFFEAF3F5),
        ),
        textTheme: ThemeData.light().textTheme.apply(
          bodyColor: const Color(0xFF0F2C3A),
          displayColor: const Color(0xFF0F2C3A),
          fontFamily: 'Roboto',
        ),
      ),
      home: const HomeScreen(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/perfil': (_) => const UserAreaPage(),
        '/forum': (_) => const ForumPage(),
        '/aprenda': (_) => const AprendaSobrePage(),
        '/minhas-postagens': (_) => const MinhasPostagensPage(),
      },
    );
  }
}
