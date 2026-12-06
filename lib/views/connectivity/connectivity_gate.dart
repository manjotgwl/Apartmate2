import 'package:flutter/material.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/views/auth/auth_gate.dart';
import 'package:opendoor/repositories/auth/auth_repository.dart';
import 'package:opendoor/views/connectivity/no_internet_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Only lets the user into the app while the device has internet, so the
/// app is online only.
class ConnectivityGate extends StatefulWidget {
  /// Creates the gate.
  const ConnectivityGate({super.key});

  @override
  State<ConnectivityGate> createState() => _ConnectivityGateState();
}

/// The state for the connectivity gate.
class _ConnectivityGateState extends State<ConnectivityGate> {
  /// Emits whenever the device gains or loses internet.
  final _connectionStream = InternetConnection().onStatusChange;

  /// Shows a loader until the first status arrives, then either the
  /// AuthGate or the no internet page.
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<InternetStatus>(
      stream: _connectionStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: AppLocalizations.of(context)!.loading,
              ),
            ),
          );
        }

        if (snapshot.data == InternetStatus.connected) {
          return AuthGate(
            authRepository: AuthRepository(Supabase.instance.client),
          );
        } else {
          return const NoInternetView();
        }
      },
    );
  }
}
