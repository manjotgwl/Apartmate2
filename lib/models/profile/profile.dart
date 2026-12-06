/// A user's profile.
class Profile {
  /// The user's id, the same as their account id.
  final String id;

  /// The name other people see.
  final String displayName;

  /// A short description the user wrote about themselves.
  final String bio;

  /// The user's phone number, if they gave one.
  final String? phoneNumber;

  /// The interests the user picked from the preset list.
  final List<String> interests;

  /// Link to the user's profile picture, or null if they haven't added one.
  final String? avatarUrl;

  /// Creates a profile from all of its fields.
  const Profile({
    required this.id,
    required this.displayName,
    required this.bio,
    this.phoneNumber,
    required this.interests,
    this.avatarUrl,
  });

  /// Creates a profile from a map of column names to values.
  ///
  /// params:
  /// - json: the row Supabase returned
  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      displayName: json["display_name"] as String,
      bio: json['bio'] as String,
      phoneNumber: json['phone_number'] as String?,
      interests: List<String>.from(json['interests'] ?? []),
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  /// Converts the profile to a map of column names to values.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'bio': bio,
      'phone_number': phoneNumber,
      'interests': interests,
      'avatar_url': avatarUrl,
    };
  }
}
