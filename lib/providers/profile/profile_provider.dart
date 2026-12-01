import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:opendoor/models/profile/profile.dart';
import 'package:opendoor/models/profile/profile_problem.dart';
import 'package:opendoor/repositories/profile/profile_repository.dart';

// Profile Provider that basically proxies the Methods found in
// profile repository. This is necessary to keep the app functioning
// locally as well.
class ProfileProvider extends ChangeNotifier {
  final ProfileRepository _repository; // the profile table in remote db

  Profile? _profile; // current profile, local
  bool _isLoading = false; // flag used to show that profile is
  // info is loading or not
  bool _disposed = false;
  ProfileProblem? _error;

  ProfileProvider(this._repository);

  // getters
  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  ProfileProblem? get error => _error;

  // tries to update the local profile to a profile with matching id from the remote db
  Future<void> loadProfile(String id) async {
    _isLoading = true;
    _error = null;
    _notify(); // must notify listeners here because we updated isLoading

    try {
      _profile = await _repository.getProfile(id);
    } catch (e) {
      _error = ProfileProblem.loadFailed;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // Update the profile stored both locally and in the db.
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

  // use to guard against calling notifyListeners on an already disposed
  // provider
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}
