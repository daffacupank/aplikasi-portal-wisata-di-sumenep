import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/destinasi_model.dart';
import '../utils/shared_prefs_helper.dart';

class FavoritService {
  Future<List<DestinasiModel>> getFavorit() async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.get(
      Uri.parse(ApiConstants.favorit),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['favorit'] as List).map((d) => DestinasiModel.fromJson(d)).toList();
    }
    return [];
  }

  Future<Map<String, dynamic>> addFavorit(int idDestinasi) async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.post(
      Uri.parse(ApiConstants.favorit),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'id_destinasi': idDestinasi}),
    );
    return jsonDecode(response.body);
  }

  Future<void> removeFavorit(int id) async {
    final token = await SharedPrefsHelper.getToken();
    await http.delete(
      Uri.parse('${ApiConstants.favorit}/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<void> removeFavoritByDestinasi(int idDestinasi) async {
    final token = await SharedPrefsHelper.getToken();
    await http.delete(
      Uri.parse('${ApiConstants.favorit}/destinasi/$idDestinasi'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<Map<String, dynamic>> checkFavorit(int idDestinasi) async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.get(
      Uri.parse('${ApiConstants.favorit}/check/$idDestinasi'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return {'is_favorit': false};
  }
}
