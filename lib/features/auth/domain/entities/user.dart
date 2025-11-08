class AppUser {
  final String uid;
  final String email;
  final String name;
  final String? phone;
  final String? photoUrl;

  AppUser({
    required this.uid,
    required this.email,
    required this.name,
    this.phone,
    this.photoUrl,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'],
      email: map['email'],
      name: map['name'],
      phone: map['phone'],
      photoUrl: map['photoUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'phone': phone,
      'photoUrl': photoUrl,
    };
  }
}
