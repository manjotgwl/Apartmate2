import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:opendoor/models/profile/profile.dart';

/// Reads and updates the profiles table in Supabase.
class ProfileRepository {
  /// The Supabase client used for every query.
  final SupabaseClient _client;

  /// Creates the repository.
  ///
  /// params:
  /// - client: the signed-in Supabase client
  ProfileRepository(this._client);

  /// Loads one profile and makes sure only one row comes back.
  ///
  /// params:
  /// - id: the user's id
  /// returns: that user's profile
  Future<Profile> getProfile(String id) async {
    final data = await _client.from('profiles').select().eq('id', id).single();

    return Profile.fromJson(data);
  }

  /// Loads every other user's public details for the Home screen's
  /// people deck. Phone numbers are left out.
  ///
  /// params:
  /// - currentUserId: the signed-in user's id, left out of the results
  /// returns: the other users' profiles
  Future<List<Profile>> getRecommendationProfiles(String currentUserId) async {
    final rows = await _client
        .from('profiles')
        .select('id, display_name, bio, interests, avatar_url')
        .neq('id', currentUserId);
    return rows.map(Profile.fromJson).toList();
  }

  /// Saves the display name, bio, phone number, and interests for the
  /// matching profile.
  ///
  /// params:
  /// - profile: the profile with the new values
  Future<void> updateProfile(Profile profile) async {
    await _client
        .from('profiles')
        .update({
          'display_name': profile.displayName,
          'bio': profile.bio,
          'phone_number': profile.phoneNumber,
          'interests': profile.interests,
        })
        .eq('id', profile.id);
  }

  /// Uploads a new profile picture to the avatars storage bucket and
  /// saves its link on the user's profile.
  ///
  /// params:
  /// - userId: the signed-in user's id, which is also their photo folder
  /// - bytes: the picture the user picked
  /// returns: the picture's link
  Future<String> uploadAvatar(String userId, Uint8List bytes) async {
    final path = '$userId/avatar.jpg';
    final bucket = _client.storage.from('avatars');
    await bucket.uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'),
    );
    final url =
        '${bucket.getPublicUrl(path)}?v=${DateTime.now().millisecondsSinceEpoch}';
    await _client.from('profiles').update({'avatar_url': url}).eq('id', userId);
    return url;
  }
}
