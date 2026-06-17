import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import '../constants/api_constants.dart';
import '../models/destinasi_model.dart';
import '../utils/shared_prefs_helper.dart';

class DestinasiService {
  Future<List<DestinasiModel>> getAllDestinasi({String? kategori, String? search, String? sort, int? limit}) async {
    String url = ApiConstants.destinasi;
    List<String> params = [];
    if (kategori != null) params.add('kategori=$kategori');
    if (search != null) params.add('search=$search');
    if (sort != null) params.add('sort=$sort');
    if (limit != null) params.add('limit=$limit');
    if (params.isNotEmpty) url += '?${params.join('&')}';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return (data['destinasi'] as List).map((d) => DestinasiModel.fromJson(d)).toList();
    }
    return [];
  }

  Future<DestinasiModel?> getDestinasiById(int id) async {
    final response = await http.get(Uri.parse('${ApiConstants.destinasi}/$id'));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return DestinasiModel.fromJson(data['destinasi']);
    }
    return null;
  }

  Future<Map<String, dynamic>> createDestinasi({
    required Map<String, String> fields,
    File? gambar,
    List<File>? galeri,
  }) async {
    final token = await SharedPrefsHelper.getToken();
    var request = http.MultipartRequest('POST', Uri.parse(ApiConstants.destinasi));
    request.headers['Authorization'] = 'Bearer $token';
    fields.forEach((key, value) => request.fields[key] = value);

    if (gambar != null) {
      final mimeType = lookupMimeType(gambar.path) ?? 'image/jpeg';
      final parts = mimeType.split('/');
      request.files.add(await http.MultipartFile.fromPath('gambar', gambar.path,
          contentType: MediaType(parts[0], parts[1])));
    }
    if (galeri != null) {
      for (var file in galeri) {
        final mimeType = lookupMimeType(file.path) ?? 'image/jpeg';
        final parts = mimeType.split('/');
        request.files.add(await http.MultipartFile.fromPath('galeri', file.path,
            contentType: MediaType(parts[0], parts[1])));
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> updateDestinasi(int id, {
    required Map<String, String> fields,
    File? gambar,
    List<File>? galeri,
  }) async {
    final token = await SharedPrefsHelper.getToken();
    var request = http.MultipartRequest('PUT', Uri.parse('${ApiConstants.destinasi}/$id'));
    request.headers['Authorization'] = 'Bearer $token';
    fields.forEach((key, value) => request.fields[key] = value);

    if (gambar != null) {
      final mimeType = lookupMimeType(gambar.path) ?? 'image/jpeg';
      final parts = mimeType.split('/');
      request.files.add(await http.MultipartFile.fromPath('gambar', gambar.path,
          contentType: MediaType(parts[0], parts[1])));
    }
    if (galeri != null) {
      for (var file in galeri) {
        final mimeType = lookupMimeType(file.path) ?? 'image/jpeg';
        final parts = mimeType.split('/');
        request.files.add(await http.MultipartFile.fromPath('galeri', file.path,
            contentType: MediaType(parts[0], parts[1])));
      }
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    return jsonDecode(response.body);
  }

  Future<void> deleteDestinasi(int id) async {
    final token = await SharedPrefsHelper.getToken();
    await http.delete(
      Uri.parse('${ApiConstants.destinasi}/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }

  Future<Map<String, dynamic>> getStats() async {
    final token = await SharedPrefsHelper.getToken();
    final response = await http.get(
      Uri.parse(ApiConstants.destinasiStats),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) return jsonDecode(response.body);
    return {};
  }
}
