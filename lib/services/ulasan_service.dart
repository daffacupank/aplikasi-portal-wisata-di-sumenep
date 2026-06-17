import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/ulasan_model.dart';
import '../utils/shared_prefs_helper.dart';

class UlasanService {
  Future<List<UlasanModel>> getUlasanByDestinasi(int idDestinasi) async {
    final response = await http.get(Uri.parse('${ApiConstants.ulasan}/$idDestinasi'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['ulasan'] as List).map((u) => UlasanModel.fromJson(u)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> createUlasan(int idDestinasi, int rating, String komentar) async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.post(
      Uri.parse(ApiConstants.ulasan),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'id_destinasi': idDestinasi, 'rating': rating, 'komentar': komentar}),
    );
    return jsonDecode(response.body);
  }

  Future<void> deleteUlasan(int id) async {
    final token = await SharedPrefsHelper.getToken();
    await http.delete(
      Uri.parse('${ApiConstants.ulasan}/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<List<UlasanModel>> getAllUlasan() async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.ulasan}/all'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['ulasan'] as List).map((u) => UlasanModel.fromJson(u)).toList();
    }
    return [];
  }
}
