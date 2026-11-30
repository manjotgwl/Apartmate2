import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:opendoor/views/connectivity_gate.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opendoor/app_theme.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // using an env file for database connection parameters
  await dotenv.load(fileName: '.env');

  await Supabase.initialize(
    url: dotenv.get('SUPABASE_URL'),
    publishableKey: dotenv.get('SUPABASE_KEY'),
  );

  final preferences = await SharedPreferences.getInstance();

  runApp(
    Provider<SharedPreferences>.value(
      value: preferences,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // must pass the connectivity gate to first enter the app,
    // making the app online only
    return MaterialApp(theme: AppTheme.light, home: const ConnectivityGate());
  }
}