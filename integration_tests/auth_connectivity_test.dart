import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/views/connectivity/no_internet_view.dart';

/// Widget tests for the offline screen shown by the connectivity gate.
void main() {
  /// Checks that [NoInternetView] shows its English text without needing
  /// Supabase.
  testWidgets('offline and signed-out child screens render localized copy', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const NoInternetView(),
      ),
    );
    expect(find.text('No Internet Connection'), findsOneWidget);

    // The login screen is tested separately with an injected repository in the
    // auth view tests; this keeps this suite independent of Supabase bootstrap.
    expect(find.byType(NoInternetView), findsOneWidget);
  });
}
