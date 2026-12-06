import 'package:flutter/material.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:opendoor/repositories/auth/auth_repository.dart';

/// Signup page.
class SignupView extends StatefulWidget {
  /// Creates the account with Supabase.
  final AuthRepository authRepository;

  /// Creates the signup page.
  ///
  /// params:
  /// - authRepository: used to register the new user
  const SignupView({super.key, required this.authRepository});

  @override
  State<SignupView> createState() => _SignupViewState();
}

/// The state for the signup page.
class _SignupViewState extends State<SignupView> {
  /// Lets us run the validators of every text field at once.
  final _formKey = GlobalKey<FormState>();

  /// Text field for the email.
  final _emailController = TextEditingController();

  /// Text field for the password.
  final _passwordController = TextEditingController();

  /// Text field for confirming the password.
  final _confirmPasswordController = TextEditingController();

  /// Text field for the display name.
  final _displayNameController = TextEditingController();

  /// Text field for the phone number, starting with the +1 country code.
  final _phoneController = TextEditingController(text: '+1');

  /// Whether a signup request is already underway.
  bool _isLoading = false;

  /// Whether the password fields are hidden.
  bool _obscurePassword = true;

  /// Error shown under the fields, or null when there is none.
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _displayNameController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Validates the form and registers the user, then goes back to login.
  /// Shows an error if it fails.
  Future<void> _signUp() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // no session means the user still has to verify their email
      final response = await widget.authRepository.signUp(
        _emailController.text.trim(),
        _passwordController.text,
        _phoneController.text.trim(),
        _displayNameController.text.trim(),
      );

      if (!mounted) {
        return;
      }

      if (response.session == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.checkEmailConfirmation)));
      }

      Navigator.pop(context);
    } on AuthException {
      // AuthGate may remove this view before signUp finishes, and setState on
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

  /// Builds the signup form with the sign up button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.signUp)),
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
                    controller: _displayNameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.displayName,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return l10n.enterDisplayName;
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.phoneNumber,
                      hintText: '+12061234567',
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty ||
                          value.trim() == '+1') {
                        return l10n.enterPhoneNumber;
                      }

                      if (!RegExp(r'^\+[1-9]\d{1,14}$')
                          .hasMatch(value.trim())) {
                        return l10n.phoneCountryCode;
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

                      if (value.length < 8) {
                        return l10n.passwordMinLength;
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: l10n.confirmPassword,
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
                      if (value != _passwordController.text) {
                        return l10n.passwordsDoNotMatch;
                      }
                      return null;
                    },
                  ),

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
                      onPressed: _isLoading ? null : _signUp,
                      child: _isLoading
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                semanticsLabel: l10n.loading,
                              ),
                            )
                          : Text(l10n.signUp),
                    ),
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
