class ApiConstants {
  // Ganti dengan IP address komputer Anda saat development
  // Untuk emulator Android: 10.0.2.2
  // Untuk device fisik: IP address lokal (contoh: 192.168.1.100)
  static const String baseUrl = 'http://10.0.2.2:3000';
  static const String apiUrl = '$baseUrl/api';
  static const String uploadsUrl = '$baseUrl/uploads';

  // Auth
  static const String register = '$apiUrl/register';
  static const String login = '$apiUrl/login';
  static const String profile = '$apiUrl/profile';
  static const String changePassword = '$apiUrl/change-password';
  static const String users = '$apiUrl/users';

  // Destinasi
  static const String destinasi = '$apiUrl/destinasi';
  static const String destinasiStats = '$apiUrl/destinasi/stats/count';

  // Kategori
  static const String kategori = '$apiUrl/kategori';

  // Favorit
  static const String favorit = '$apiUrl/favorit';

  // Ulasan
  static const String ulasan = '$apiUrl/ulasan';
}
