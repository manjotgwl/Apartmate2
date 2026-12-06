import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:opendoor/models/profile/profile.dart';
import 'package:opendoor/models/profile/profile_problem.dart';
import 'package:opendoor/repositories/profile/profile_repository.dart';

/// Profile Provider that basically proxies the Methods found in
/// profile repository. This is necessary to keep the app functioning
/// locally as well.
class ProfileProvider extends ChangeNotifier {
  /// Reads and writes the profiles table in the remote db.
  final ProfileRepository _repository;

  /// The current profile, kept locally.
  Profile? _profile;

  /// Whether profile info is loading or saving.
  bool _isLoading = false;

  /// Whether this provider has been disposed.
  bool _disposed = false;

  /// Why the last action failed, or null if it worked.
  ProfileProblem? _error;

  /// Creates the provider.
  ///
  /// params:
  /// - repository: reads and writes profiles in Supabase
  ProfileProvider(this._repository);

  /// The current profile, or null if it hasn't loaded.
  Profile? get profile => _profile;

  /// Whether profile info is loading or saving.
  bool get isLoading => _isLoading;

  /// Why the last action failed, or null if it worked.
  ProfileProblem? get error => _error;

  /// Tries to update the local profile to a profile with matching id from
  /// the remote db.
  ///
  /// params:
  /// - id: the id of the profile to load
  /// - signupName: the name typed at signup, used if the profile has none
  /// - signupPhone: the phone number typed at signup, used if the profile
  ///   has none
  Future<void> loadProfile(
    String id, {
    String? signupName,
    String? signupPhone,
  }) async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      final loaded = await _repository.getProfile(id);
      _profile = await _fillFromSignup(loaded, signupName, signupPhone);
    } catch (e) {
      _error = ProfileProblem.loadFailed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Updates the profile stored both locally and in the db.
  ///
  /// params:
  /// - profile: the profile with the new values
  Future<void> updateProfile(Profile profile) async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      await _repository.updateProfile(profile);
      _profile = profile;
    } catch (e) {
      _error = ProfileProblem.updateFailed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Uploads a new profile picture and shows it right away.
  ///
  /// params:
  /// - bytes: the picture the user picked
  Future<void> changeAvatar(Uint8List bytes) async {
    final current = _profile;
    if (current == null) {
      return;
    }
    _isLoading = true;
    _error = null;
    _notify();

    try {
      final url = await _repository.uploadAvatar(current.id, bytes);
      _profile = Profile(
        id: current.id,
        displayName: current.displayName,
        bio: current.bio,
        phoneNumber: current.phoneNumber,
        interests: current.interests,
        avatarUrl: url,
      );
    } catch (e) {
      _error = ProfileProblem.avatarFailed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// Fills a blank name or phone number from what the user typed at
  /// signup and saves it. If saving fails, the filled-in values still show
  /// so the user can save them from the Profile tab.
  ///
  /// params:
  /// - loaded: the profile read from the db
  /// - signupName: the name typed at signup, or null
  /// - signupPhone: the phone number typed at signup, or null
  /// returns: the profile with any blank fields filled in
  Future<Profile> _fillFromSignup(
    Profile loaded,
    String? signupName,
    String? signupPhone,
  ) async {
    final needsName =
        loaded.displayName.trim().isEmpty &&
        (signupName?.trim().isNotEmpty ?? false);
    final needsPhone =
        (loaded.phoneNumber?.trim().isEmpty ?? true) &&
        (signupPhone?.trim().isNotEmpty ?? false);
    if (!needsName && !needsPhone) {
      return loaded;
    }
    final filled = Profile(
      id: loaded.id,
      displayName: needsName ? signupName!.trim() : loaded.displayName,
      bio: loaded.bio,
      phoneNumber: needsPhone ? signupPhone!.trim() : loaded.phoneNumber,
      interests: loaded.interests,
      avatarUrl: loaded.avatarUrl,
    );
    try {
      await _repository.updateProfile(filled);
    } catch (e) {
      return filled;
    }
    return filled;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// Notifies listeners unless the provider was already disposed.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}
