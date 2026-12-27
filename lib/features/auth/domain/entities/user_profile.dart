/// Supported gender options collected during new-user onboarding.
enum UserGender {
  male('Male'),
  female('Female'),
  other('Other');

  const UserGender(this.label);
  final String label;

  static UserGender? fromName(String? value) {
    if (value == null) return null;
    for (final gender in UserGender.values) {
      if (gender.name == value) return gender;
    }
    return null;
  }
}

/// User profile details stored after authentication.
class UserProfile {
  const UserProfile({
    required this.uid,
    this.displayName,
    this.phoneNumber,
    this.email,
    this.gender,
    this.photoPath,
    this.photoUrl,
    this.isCompleted = false,
  });

  final String uid;
  final String? displayName;
  final String? phoneNumber;
  final String? email;
  final UserGender? gender;
  final String? photoPath;
  final String? photoUrl;
  final bool isCompleted;

  bool get hasName => displayName != null && displayName!.trim().isNotEmpty;

  UserProfile copyWith({
    String? displayName,
    String? phoneNumber,
    String? email,
    UserGender? gender,
    bool clearGender = false,
    String? photoPath,
    bool clearPhotoPath = false,
    String? photoUrl,
    bool? isCompleted,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      gender: clearGender ? null : (gender ?? this.gender),
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      photoUrl: photoUrl ?? this.photoUrl,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'displayName': displayName,
        'phoneNumber': phoneNumber,
        'email': email,
        'gender': gender?.name,
        'photoPath': photoPath,
        'photoUrl': photoUrl,
        'isCompleted': isCompleted,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String,
      displayName: json['displayName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      gender: UserGender.fromName(json['gender'] as String?),
      photoPath: json['photoPath'] as String?,
      photoUrl: json['photoUrl'] as String?,
      isCompleted: (json['isCompleted'] as bool?) ?? false,
    );
  }
}
