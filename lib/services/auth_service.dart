import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../constants/api_constants.dart';
import '../models/user_model.dart';
import '../utils/shared_prefs_helper.dart';

class AuthService {
  Future<Map<String, dynamic>> register(String nama, String email, String password) async {
    final response = await http.post(
      Uri.parse(ApiConstants.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'nama': nama, 'email': email, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse(ApiConstants.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['token'] != null) {
      final user = data['user'];
      await SharedPrefsHelper.saveLoginData(
        token: data['token'],
        userId: user['id_user'],
        nama: user['nama'],
        email: user['email'],
        role: user['role'],
        fotoProfil: user['foto_profil'],
      );
    }
    return data;
  }

  Future<UserModel?> getProfile() async {
    final token = await SharedPrefsHelper.getToken();
    if (token == null) return null;
    final response = await http.get(
      Uri.parse(ApiConstants.profile),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return UserModel.fromJson(data['user']);
    }
    return null;
  }

  Future<Map<String, dynamic>> updateProfile(String nama, {File? foto}) async {
    final token = await SharedPrefsHelper.getToken();
    var request = http.MultipartRequest('PUT', Uri.parse(ApiConstants.profile));
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['nama'] = nama;
    if (foto != null) {
      final mimeType = lookupMimeType(foto.path) ?? 'image/jpeg';
      final parts = mimeType.split('/');
      request.files.add(await http.MultipartFile.fromPath(
        'foto_profil', foto.path,
        contentType: MediaType(parts[0], parts[1]),
      ));
    }
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> changePassword(String passwordLama, String passwordBaru) async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.put(
      Uri.parse(ApiConstants.changePassword),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'password_lama': passwordLama, 'password_baru': passwordBaru}),
    );
    return jsonDecode(response.body);
  }

  Future<List<UserModel>> getAllUsers() async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.get(
      Uri.parse(ApiConstants.users),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['users'] as List).map((u) => UserModel.fromJson(u)).toList();
    }
    return [];
  }

  Future<void> deleteUser(int id) async {
    final token = await SharedPrefsHelper.getToken();
    await http.delete(
      Uri.parse('${ApiConstants.users}/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }
}
