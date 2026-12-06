import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/views/auth/signup_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:opendoor/repositories/auth/auth_repository.dart';

/// Login page.
class LoginView extends StatefulWidget {
  /// Signs the user in with Supabase.
  final AuthRepository authRepository;

  /// Creates the login page.
  ///
  /// params:
  /// - authRepository: used to sign in and passed on to the signup page
  const LoginView({super.key, required this.authRepository});

  @override
  State<LoginView> createState() => _LoginViewState();
}

/// The state for the login page.
class _LoginViewState extends State<LoginView> {
  /// Lets us run the validators of every text field at once.
  final _formKey = GlobalKey<FormState>();

  /// Text field for the email.
  final _emailController = TextEditingController();

  /// Text field for the password.
  final _passwordController = TextEditingController();

  /// Whether a login request is already underway.
  bool _isLoading = false;

  /// Whether the password is hidden.
  bool _obscurePassword = true;

  /// Error shown under the fields, or null when there is none.
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Validates the form and signs the user in, showing an error if it fails.
  Future<void> _signIn() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await widget.authRepository.signIn(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } on AuthException {
      // AuthGate may remove LoginView before signIn finishes, and setState on
      // an inactive widget is an error. This applies to every mounted check here.
      if (mounted) {
        setState(() {
          _errorMessage = l10n.authFailed;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = l10n.unknownErrorTryAgain;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Builds the email and password form with the sign in button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.signIn)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: l10n.email,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.enterEmail;
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: l10n.password,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        // see: https://stackoverflow.com/questions/67881714/flutter-textformfield-obscure-password
                        tooltip: _obscurePassword
                            ? l10n.showPassword
                            : l10n.hidePassword,
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.enterPassword;
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  if (_errorMessage != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isLoading ? null : _signIn,
                      child: _isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                semanticsLabel: l10n.loading,
                              ),
                            )
                          : Text(l10n.signIn),
                    ),
                  ),

                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SignupView(
                                  authRepository: widget.authRepository,
                                ),
                              ),
                            );
                          },
                    child: Text(l10n.dontHaveAccount),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
