class UlasanModel {
  final int idUlasan;
  final int idUser;
  final int idDestinasi;
  final int rating;
  final String? komentar;
  final String? tanggal;
  final String? nama;
  final String? fotoProfil;
  final String? namaDestinasi;

  UlasanModel({
    required this.idUlasan,
    required this.idUser,
    required this.idDestinasi,
    required this.rating,
    this.komentar,
    this.tanggal,
    this.nama,
    this.fotoProfil,
    this.namaDestinasi,
  });

  factory UlasanModel.fromJson(Map<String, dynamic> json) {
    return UlasanModel(
      idUlasan: json['id_ulasan'] ?? 0,
      idUser: json['id_user'] ?? 0,
      idDestinasi: json['id_destinasi'] ?? 0,
      rating: json['rating'] ?? 0,
      komentar: json['komentar'],
      tanggal: json['tanggal'],
      nama: json['nama'],
      fotoProfil: json['foto_profil'],
      namaDestinasi: json['nama_destinasi'],
    );
  }
}
