import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/kategori_model.dart';
import '../utils/shared_prefs_helper.dart';

class KategoriService {
  Future<List<KategoriModel>> getAllKategori() async {
    final response = await http.get(Uri.parse(ApiConstants.kategori));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['kategori'] as List).map((k) => KategoriModel.fromJson(k)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> createKategori(String nama) async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.post(
      Uri.parse(ApiConstants.kategori),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'nama_kategori': nama}),
    );
    return jsonDecode(response.body);
  }

  Future<void> updateKategori(int id, String nama) async {
    final token = await SharedPrefsHelper.getToken();
    await http.put(
      Uri.parse('${ApiConstants.kategori}/$id'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'nama_kategori': nama}),
    );
  }

  Future<void> deleteKategori(int id) async {
    final token = await SharedPrefsHelper.getToken();
    await http.delete(
      Uri.parse('${ApiConstants.kategori}/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }
}
