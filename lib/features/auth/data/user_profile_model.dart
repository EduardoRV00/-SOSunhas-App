class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String emergencyKeyword1;
  final String emergencyKeyword2;
  final String emergencyContact;
  final String? phone;
  final String? birthDate;
  final String? cpf;
  final String? city;
  final String? address;
  final String? profileImageUrl;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.emergencyKeyword1,
    required this.emergencyKeyword2,
    required this.emergencyContact,
    this.phone,
    this.birthDate,
    this.cpf,
    this.city,
    this.address,
    this.profileImageUrl,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'name': name,
        'email': email,
        'emergencyKeyword1': emergencyKeyword1,
        'emergencyKeyword2': emergencyKeyword2,
        'emergencyContact': emergencyContact,
        'phone': phone,
        'birthDate': birthDate,
        'cpf': cpf,
        'city': city,
        'address': address,
        'profileImageUrl': profileImageUrl,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      emergencyKeyword1: map['emergencyKeyword1'] ?? '',
      emergencyKeyword2: map['emergencyKeyword2'] ?? '',
      emergencyContact: map['emergencyContact'] ?? '',
      phone: map['phone'],
      birthDate: map['birthDate'],
      cpf: map['cpf'],
      city: map['city'],
      address: map['address'],
      profileImageUrl: map['profileImageUrl'],
    );
  }
}
