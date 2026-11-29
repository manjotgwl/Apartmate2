class Profile {
  final String id;
  final String displayName;
  final String bio;
  final String? phoneNumber;
  final double? latitude;
  final double? longitude;

  const Profile({
    required this.id,
    required this.displayName,
    required this.bio,
    this.phoneNumber,
    this.latitude,
    this.longitude,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      displayName: json["display_name"] as String,
      bio: json['bio'] as String,
      phoneNumber: json['phone_number'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'display_name': displayName,
      'bio': bio,
      'phone_number': phoneNumber,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
