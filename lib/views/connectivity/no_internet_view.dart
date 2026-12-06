import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';

/// Tells the user that they currently do not have an internet connection
/// and thus cannot use this app.
class NoInternetView extends StatelessWidget {
  /// Creates the no internet page.
  const NoInternetView({super.key});

  /// Builds the centered wifi-off icon and message.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        // Read the message as one block, and announce it when the screen appears.
        child: MergeSemantics(
          child: Semantics(
            liveRegion: true,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.wifi_off, size: 64),
                SizedBox(height: 16),
                Text(
                  l10n.noInternetConnection,
                  style: const TextStyle(fontSize: 22),
                ),
                SizedBox(height: 8),
                Text(l10n.connectToInternet),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
