class User {
  final int id;
  final String namaLengkap;
  final String username;
  final String email;
  final String? phone;
  final String? address;
  final String role;
  final String? profileImage;

  User({
    required this.id,
    required this.namaLengkap,
    required this.username,
    required this.email,
    this.phone,
    this.address,
    required this.role,
    this.profileImage,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: int.parse(json['id'].toString()),
      namaLengkap: json['nama_lengkap'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      address: json['address'],
      role: json['role'] ?? 'user',
      profileImage: json['profile_image'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_lengkap': namaLengkap,
      'username': username,
      'email': email,
      'phone': phone,
      'address': address,
      'role': role,
      'profile_image': profileImage,
    };
  }
}
