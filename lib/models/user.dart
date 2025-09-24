class User {
  final String id;
  final String name;
  final String email;
  final String kelas;
  final String token;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.kelas,
    required this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      kelas: json['kelas'] ?? '',
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'kelas': kelas, 'token': token};
  }
}
