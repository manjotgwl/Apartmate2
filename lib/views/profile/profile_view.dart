import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:opendoor/l10n/generated/app_localizations.dart';
import 'package:opendoor/l10n/localization_helpers.dart';
import 'package:opendoor/models/profile/profile.dart';
import 'package:opendoor/providers/shared/locale_provider.dart';
import 'package:opendoor/providers/profile/profile_provider.dart';
import 'package:opendoor/views/friends/friends_section.dart';
import 'package:provider/provider.dart';

import 'package:opendoor/models/profile/interests.dart';

import 'package:opendoor/repositories/auth/auth_repository.dart';

class ProfileView extends StatefulWidget {
  final AuthRepository authRepository;

  const ProfileView({super.key, required this.authRepository});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey =
      GlobalKey<FormState>(); // so we can set up validators for each text field

  final _displayNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _phoneController = TextEditingController();

  Set<String> _selectedInterests = {};

  bool _fieldsInitialized = false;

  @override
  void dispose() {
    _displayNameController.dispose();
    _bioController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final l10n = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final provider = context
        .read<
          ProfileProvider
        >(); // access provider w/o subscribing to notifications
    // because we are just reading some info rq
    final Profile? currentProfile = provider.profile;

    // return early is profile is still loading or no profile was fetched
    if (provider.isLoading || currentProfile == null) {
      return;
    }

    final Profile updatedProfile = Profile(
      id: currentProfile.id,
      displayName: _displayNameController.text.trim(),
      bio: _bioController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      interests: _selectedInterests.toList(),
      avatarUrl: currentProfile.avatarUrl,
    );

    await provider.updateProfile(updatedProfile);

    if (!mounted) {
      return;
    }

    // If no error message, then show success
    if (provider.error == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.profileUpdated)));
    }
  }

  /// Lets the user pick a photo from their phone, shrinks it, and
  /// uploads it as their profile picture.
  Future<void> _pickPhoto() async {
    final provider = context.read<ProfileProvider>();
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked == null) {
      return;
    }
    await provider.changeAvatar(await picked.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<ProfileProvider>(); // access provider and subscribe to notifications (rebuild view if profile changes)
    final profile = provider.profile;

    // If profile not fetched, show blank profile page and a button to retry loading the profile
    if (profile == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.myProfile)),
        body: Center(
          child: provider.isLoading
              ? CircularProgressIndicator(semanticsLabel: l10n.loading)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      provider.error == null
                          ? l10n.profileNotAvailable
                          : profileProblemText(l10n, provider.error!),
                    ),
                    TextButton(
                      onPressed: () {
                        final user = widget.authRepository.currentUser;

                        if (user != null) {
                          provider.loadProfile(user.id);
                        }
                      },
                      child: Text(l10n.retry),
                    ),
                    TextButton(
                      onPressed: () async {
                        await widget.authRepository.signOut();
                      },
                      child: Text(l10n.signOut),
                    ),
                    const SizedBox(height: 24),
                    _languageSelector(l10n),
                  ],
                ),
        ),
      );
    }

    // Fill out the text controllers with the signed in profile's data once
    // when this view is accessed
    if (!_fieldsInitialized) {
      _displayNameController.text = profile.displayName;
      _bioController.text = profile.bio;
      _phoneController.text = profile.phoneNumber ?? '';
      _selectedInterests = profile.interests.toSet();
      _fieldsInitialized = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myProfile),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: provider.isLoading
                ? null
                : () async {
                    await widget.authRepository.signOut();
                  },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Semantics(
                  image: true,
                  excludeSemantics: true,
                  label: l10n.yourProfilePhoto,
                  child: CircleAvatar(
                    radius: 48,
                    backgroundImage: profile.avatarUrl == null
                        ? null
                        : NetworkImage(profile.avatarUrl!),
                    child: profile.avatarUrl == null
                        ? const Icon(Icons.person, size: 48)
                        : null,
                  ),
                ),

                TextButton.icon(
                  key: const Key('changePhotoButton'),
                  onPressed: provider.isLoading ? null : _pickPhoto,
                  icon: const Icon(Icons.photo_camera),
                  label: Text(l10n.changePhoto),
                ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _displayNameController,
                  enabled: !provider.isLoading,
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
                  controller: _bioController,
                  enabled: !provider.isLoading,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: l10n.bio,
                    alignLabelWithHint: true,
                    border: const OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _phoneController,
                  enabled: !provider.isLoading,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: l10n.phoneNumber,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.enterPhoneNumber;
                    }

                    if (!RegExp(r'^\+[1-9]\d{1,14}$').hasMatch(value.trim())) {
                      return l10n.phoneCountryCode;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                _buildInterestSelector(!provider.isLoading),

                const SizedBox(height: 16),

                if (provider.error != null)
                  Text(
                    profileProblemText(l10n, provider.error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: provider.isLoading ? null : _saveProfile,
                    child: provider.isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: l10n.loading,
                            ),
                          )
                        : Text(l10n.saveProfile),
                  ),
                ),

                const SizedBox(height: 32),

                _languageSelector(l10n),

                const SizedBox(height: 32),

                const FriendsSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _languageSelector(AppLocalizations l10n) {
    final localeProvider = context.watch<LocaleProvider>();
    final selected = localeProvider.locale?.languageCode ?? 'system';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.appLanguage,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: selected,
          decoration: InputDecoration(
            labelText: l10n.language,
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'system', child: Text(l10n.systemDefault)),
            DropdownMenuItem(value: 'en', child: Text(l10n.english)),
            DropdownMenuItem(value: 'es', child: Text(l10n.spanish)),
          ],
          onChanged: (value) {
            final locale = value == null || value == 'system'
                ? null
                : Locale(value);
            localeProvider.setLocale(locale);
          },
        ),
      ],
    );
  }

  Widget _buildInterestSelector(bool enabled) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.interests,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),

        const SizedBox(height: 8),

        Text(l10n.selectInterests),

        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: Interests.all.map((interest) {
            return FilterChip(
              label: Text(interest),
              selected: _selectedInterests.contains(interest),
              onSelected: enabled
                  ? (selected) {
                      setState(() {
                        if (selected) {
                          _selectedInterests.add(interest);
                        } else {
                          _selectedInterests.remove(interest);
                        }
                      });
                    }
                  : null,
            );
          }).toList(),
        ),
      ],
    );
  }
}
