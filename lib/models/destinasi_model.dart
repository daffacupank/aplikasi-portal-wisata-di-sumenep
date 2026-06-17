class GaleriModel {
  final int idGaleri;
  final int idDestinasi;
  final String gambar;

  GaleriModel({required this.idGaleri, required this.idDestinasi, required this.gambar});

  factory GaleriModel.fromJson(Map<String, dynamic> json) {
    return GaleriModel(
      idGaleri: json['id_galeri'] ?? 0,
      idDestinasi: json['id_destinasi'] ?? 0,
      gambar: json['gambar'] ?? '',
    );
  }
}

class DestinasiModel {
  final int idDestinasi;
  final int idKategori;
  final String namaDestinasi;
  final String? deskripsi;
  final String? alamat;
  final double? latitude;
  final double? longitude;
  final String? jamOperasional;
  final String? hargaTiket;
  final String? gambar;
  final String? fasilitas;
  final double rating;
  final String? namaKategori;
  final String? createdAt;
  final List<GaleriModel> galeri;
  // Favorit tracking
  int? idFavorit;

  DestinasiModel({
    required this.idDestinasi,
    required this.idKategori,
    required this.namaDestinasi,
    this.deskripsi,
    this.alamat,
    this.latitude,
    this.longitude,
    this.jamOperasional,
    this.hargaTiket,
    this.gambar,
    this.fasilitas,
    this.rating = 0.0,
    this.namaKategori,
    this.createdAt,
    this.galeri = const [],
    this.idFavorit,
  });

  factory DestinasiModel.fromJson(Map<String, dynamic> json) {
    List<GaleriModel> galeriList = [];
    if (json['galeri'] != null) {
      galeriList = (json['galeri'] as List).map((g) => GaleriModel.fromJson(g)).toList();
    }

    return DestinasiModel(
      idDestinasi: json['id_destinasi'] ?? 0,
      idKategori: json['id_kategori'] ?? 0,
      namaDestinasi: json['nama_destinasi'] ?? '',
      deskripsi: json['deskripsi'],
      alamat: json['alamat'],
      latitude: json['latitude'] != null ? double.tryParse(json['latitude'].toString()) : null,
      longitude: json['longitude'] != null ? double.tryParse(json['longitude'].toString()) : null,
      jamOperasional: json['jam_operasional'],
      hargaTiket: json['harga_tiket'],
      gambar: json['gambar'],
      fasilitas: json['fasilitas'],
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) ?? 0.0 : 0.0,
      namaKategori: json['nama_kategori'],
      createdAt: json['created_at'],
      galeri: galeriList,
      idFavorit: json['id_favorit'],
    );
  }
}
