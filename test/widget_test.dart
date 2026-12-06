import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opendoor/app_theme.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/providers/shared/locale_provider.dart';
import 'package:opendoor/views/shared/app_logo.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds the app shell the same way MyApp does, with a simple home screen
/// so the test doesn't need the internet or Supabase.
Widget buildShell(LocaleProvider localeProvider) {
  return ChangeNotifierProvider<LocaleProvider>.value(
    value: localeProvider,
    child: Consumer<LocaleProvider>(
      builder: (context, locale, child) {
        return MaterialApp(
          theme: AppTheme.light,
          locale: locale.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            appBar: AppBar(title: const AppLogo()),
            body: Builder(
              builder: (context) {
                return Text(AppLocalizations.of(context)!.addToCalendar);
              },
            ),
          ),
        );
      },
    ),
  );
}

/// Widget tests for the app shell: the logo and language switching.
void main() {
  /// Starts every test with empty saved preferences.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  /// Checks that the logo shows its text and has a matching semantics label.
  testWidgets('shows the Open Door logo', (tester) async {
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(buildShell(LocaleProvider(preferences)));
    await tester.pumpAndSettle();

    expect(find.text('OpenDoor'), findsOneWidget);
    expect(find.bySemanticsLabel('OpenDoor'), findsOneWidget);
  });

  /// Checks that switching [LocaleProvider] to Spanish replaces the English
  /// text on screen.
  testWidgets('switching to Spanish updates the app text', (tester) async {
    final preferences = await SharedPreferences.getInstance();
    final localeProvider = LocaleProvider(preferences);
    await localeProvider.setLocale(const Locale('en'));
    await tester.pumpWidget(buildShell(localeProvider));
    await tester.pumpAndSettle();

    expect(find.text('Add to Google Calendar'), findsOneWidget);

    await localeProvider.setLocale(const Locale('es'));
    await tester.pumpAndSettle();

    expect(find.text('Añadir a Google Calendar'), findsOneWidget);
    expect(find.text('Add to Google Calendar'), findsNothing);
  });
}
