class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String emergencyKeyword1;
  final String emergencyKeyword2;
  final String emergencyContact;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.emergencyKeyword1,
    required this.emergencyKeyword2,
    required this.emergencyContact,
  });

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'emergencyKeyword1': emergencyKeyword1,
    'emergencyKeyword2': emergencyKeyword2,
    'emergencyContact': emergencyContact,
  };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      emergencyKeyword1: map['emergencyKeyword1'] ?? '',
      emergencyKeyword2: map['emergencyKeyword2'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
    );
  }
}
