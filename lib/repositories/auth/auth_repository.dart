import 'package:supabase_flutter/supabase_flutter.dart';

/// Provides access to Supabase's session management.
class AuthRepository {
  /// The Supabase client whose auth session this repository manages.
  final SupabaseClient _client;

  /// Creates the repository.
  ///
  /// params:
  /// - client: the Supabase client
  AuthRepository(this._client);

  /// The user in the current session, null when signed out.
  User? get currentUser => _client.auth.currentUser;

  /// Events such as signing in and signing out.
  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// Registers a user.
  ///
  /// params:
  /// - email: the new user's email
  /// - password: the new user's password
  /// - phoneNumber: the new user's phone number, saved but not verified
  /// - displayName: the name other people see, copied into the profile
  Future<AuthResponse> signUp(
    String email,
    String password,
    String phoneNumber,
    String displayName,
  ) {
    return _client.auth.signUp(
      email: email,
      password: password,
      // not the phone field, which would make the user verify the number;
      // it's only used for item lending, so it stays unverified for now
      data: {'phone_number': phoneNumber, 'display_name': displayName},
    );
  }

  /// Starts a session using the user's email and password.
  ///
  /// params:
  /// - email: the user's email
  /// - password: the user's password
  Future<AuthResponse> signIn(String email, String password) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  /// Ends the current session.
  Future<void> signOut() {
    return _client.auth.signOut();
  }
}
