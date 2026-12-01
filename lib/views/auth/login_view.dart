import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/views/auth/signup_view.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:opendoor/repositories/auth/auth_repository.dart';

// Login page
class LoginView extends StatefulWidget {
  final AuthRepository authRepository;

  const LoginView({super.key, required this.authRepository});

  @override
  State<LoginView> createState() => _LoginViewState();
}

// The state for the login page
class _LoginViewState extends State<LoginView> {
  final _formKey =
      GlobalKey<FormState>(); // so we can set up validators for each text field
  final _emailController = TextEditingController(); // text field for email
  final _passwordController =
      TextEditingController(); // text field for password

  bool _isLoading =
      false; // keep track or whether or not a login request is already underway
  bool _obscurePassword = true; // show or hide password
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final l10n = AppLocalizations.of(context)!;
    // stop sign in if a sign is already underway (via isLoading) or if the validators for all fields return
    // false (i.e. empty email/password, etc)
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
      // when Authentication succeeds, AuthGate might have already removed LoginView from
      // the widget tree before signIn finishes, and setState on an inactive widget is
      // ane error

      // True for the rest of the if (mounted) checks in this file as well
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

  // The widgets the are actually shown on the login page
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
                      // validate email
                      if (value == null || value.trim().isEmpty) {
                        return l10n.enterEmail;
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16), // effectively a Spacer

                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword, // use field to hide password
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

                  if (_errorMessage != null) // show error message if not empty
                    Semantics(
                      liveRegion: true, // announce the error when it appears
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
                      onPressed: _isLoading ? null : _signIn, // hide sign in button in case sign in is already
                      // being processed and to avoid double sign in calls
                      child: _isLoading
                          ? SizedBox(
                              // show a loading circle if sign is already being processed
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
