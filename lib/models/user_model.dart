class UserModel {
  final int idUser;
  final String nama;
  final String email;
  final String? fotoProfil;
  final String role;
  final String? createdAt;

  UserModel({
    required this.idUser,
    required this.nama,
    required this.email,
    this.fotoProfil,
    required this.role,
    this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUser: json['id_user'] ?? 0,
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      fotoProfil: json['foto_profil'],
      role: json['role'] ?? 'user',
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id_user': idUser,
        'nama': nama,
        'email': email,
        'foto_profil': fotoProfil,
        'role': role,
        'created_at': createdAt,
      };

  bool get isAdmin => role == 'admin';
}
