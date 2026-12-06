import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/providers/shared/locale_provider.dart';
import 'package:opendoor/views/connectivity/connectivity_gate.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:opendoor/app_theme.dart';

/// Loads the .env settings, connects to Supabase, restores the saved
/// language, and starts the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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

/// The root widget. Sets the theme and language, and starts at the
/// connectivity gate.
class MyApp extends StatelessWidget {
  /// Creates the root widget.
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleProvider>();
    // the app is online only, so the connectivity gate comes first
    return MaterialApp(
      theme: AppTheme.light,
      locale: locale.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const ConnectivityGate(),
    );
  }
}
