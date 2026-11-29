import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile.dart';

// Reads and updates the profiles table in Supabase
class ProfileRepository {
  final SupabaseClient _client;

  ProfileRepository(this._client);

  // Loads the profile for passed in id, makes sure only one row is returned
  Future<Profile> getProfile(String id) async {
    final data = await _client.from('profiles').select().eq('id', id).single();

    // since returned info is in json, we must parse that into an actual
    // profile object
    return Profile.fromJson(data);
  }

  /// Loads public profile fields for the home recommendation deck.
  /// Location fields are optional; profiles without coordinates remain eligible.
  Future<List<Profile>> getRecommendationProfiles(String currentUserId) async {
    final rows = await _client
        .from('profiles')
        .select('id, display_name, bio, latitude, longitude')
        .neq('id', currentUserId);
    return (rows as List)
        .map((row) => Profile.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  // Saves the display name, bio, and phone number for the matching profile
  Future<void> updateProfile(Profile profile) async {
    await _client
        .from('profiles')
        .update({
          'display_name': profile.displayName,
          'bio': profile.bio,
          'phone_number': profile.phoneNumber,
        })
        .eq('id', profile.id);
  }
}
