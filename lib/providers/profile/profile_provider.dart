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
  Future<void> loadProfile(String id) async {
    _isLoading = true;
    _error = null;
    _notify();

    try {
      _profile = await _repository.getProfile(id);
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
