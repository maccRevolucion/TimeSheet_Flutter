import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timesheet_clean/data/providers/storage_provider.dart';
import 'package:timesheet_clean/presentation/screens/welcome_screen.dart';

void main() async {
  // Asegurarse de que Flutter esté inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  runApp(
    // ProviderScope es equivalente a @AndroidEntryPoint en tu MainActivity
    ProviderScope(
      overrides: [
        // Sobrescribir el provider de SharedPreferences con la instancia real
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Timesheet App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5BA67C), // Tu color verde
        ),
        useMaterial3: true,
      ),
      home: const WelcomeScreen(), // Esta es la del archivo welcome_screen.dart
    );
  }
}