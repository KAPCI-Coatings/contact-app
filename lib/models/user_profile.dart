/// Profile data stored at `users/{uid}` in Firestore. Authentication itself
/// (password, session) is handled entirely by Firebase Auth -- this class
/// only holds the profile fields the user can see/edit.
class UserProfile {
  final String uid;
  final String username;
  final String name;
  final String? email;
  final String? phone;
  final String? imageUrl;
  final String localeCode;

  UserProfile({
    required this.uid,
    required this.username,
    required this.name,
    this.email,
    this.phone,
    this.imageUrl,
    this.localeCode = 'en',
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }

  UserProfile copyWith({
    String? username,
    String? name,
    String? email,
    String? phone,
    String? imageUrl,
    String? localeCode,
    bool clearImage = false,
    bool clearEmail = false,
    bool clearPhone = false,
  }) {
    return UserProfile(
      uid: uid,
      username: username ?? this.username,
      name: name ?? this.name,
      email: clearEmail ? null : (email ?? this.email),
      phone: clearPhone ? null : (phone ?? this.phone),
      imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
      localeCode: localeCode ?? this.localeCode,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'username': username,
      'name': name,
      'email': email,
      'phone': phone,
      'imageUrl': imageUrl,
      'localeCode': localeCode,
    };
  }

  factory UserProfile.fromFirestore(String uid, Map<String, dynamic> data) {
    return UserProfile(
      uid: uid,
      username: data['username'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String?,
      phone: data['phone'] as String?,
      imageUrl: data['imageUrl'] as String?,
      localeCode: data['localeCode'] as String? ?? 'en',
    );
  }
}
