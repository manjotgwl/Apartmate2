class Profile {
  final String id;
  final String displayName;
  final String bio;
  final String? phoneNumber;

  final List<String> interests;

  /// Link to the user's profile picture, or null if they haven't added one.
  final String? avatarUrl;

  const Profile({
    required this.id,
    required this.displayName,
    required this.bio,
    this.phoneNumber,
    required this.interests,
    this.avatarUrl,
  });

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
