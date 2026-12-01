import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/providers/shared/locale_provider.dart';
import 'package:opendoor/views/connectivity/connectivity_gate.dart';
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
  final localeProvider = LocaleProvider(preferences);

  runApp(
    MultiProvider(
      providers: [
        Provider<SharedPreferences>.value(value: preferences),
        ChangeNotifierProvider<LocaleProvider>.value(value: localeProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    // must pass the connectivity gate to first enter the app,
    // making the app online only
    return MaterialApp(
      theme: AppTheme.light,
      locale: locale.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const ConnectivityGate(),
    );
  }
}
