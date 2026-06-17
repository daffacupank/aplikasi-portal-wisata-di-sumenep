import 'dart:io';
import 'package:flutter/material.dart';
import '../models/destinasi_model.dart';
import '../services/destinasi_service.dart';

class DestinasiProvider extends ChangeNotifier {
  final DestinasiService _service = DestinasiService();
  List<DestinasiModel> _allDestinasi = [];
  List<DestinasiModel> _popularDestinasi = [];
  List<DestinasiModel> _latestDestinasi = [];
  DestinasiModel? _selectedDestinasi;
  bool _isLoading = false;
  Map<String, dynamic> _stats = {};

  List<DestinasiModel> get allDestinasi => _allDestinasi;
  List<DestinasiModel> get popularDestinasi => _popularDestinasi;
  List<DestinasiModel> get latestDestinasi => _latestDestinasi;
  DestinasiModel? get selectedDestinasi => _selectedDestinasi;
  bool get isLoading => _isLoading;
  Map<String, dynamic> get stats => _stats;

  Future<void> loadAllDestinasi({String? kategori, String? search}) async {
    _isLoading = true;
    notifyListeners();
    _allDestinasi = await _service.getAllDestinasi(kategori: kategori, search: search);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadPopularDestinasi() async {
    _popularDestinasi = await _service.getAllDestinasi(sort: 'popular', limit: 5);
    notifyListeners();
  }

  Future<void> loadLatestDestinasi() async {
    _latestDestinasi = await _service.getAllDestinasi(sort: 'latest', limit: 5);
    notifyListeners();
  }

  Future<void> loadDestinasiDetail(int id) async {
    _isLoading = true;
    notifyListeners();
    _selectedDestinasi = await _service.getDestinasiById(id);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createDestinasi({required Map<String, String> fields, File? gambar, List<File>? galeri}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.createDestinasi(fields: fields, gambar: gambar, galeri: galeri);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateDestinasi(int id, {required Map<String, String> fields, File? gambar, List<File>? galeri}) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _service.updateDestinasi(id, fields: fields, gambar: gambar, galeri: galeri);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteDestinasi(int id) async {
    await _service.deleteDestinasi(id);
    _allDestinasi.removeWhere((d) => d.idDestinasi == id);
    notifyListeners();
  }

  Future<void> loadStats() async {
    final result = await _service.getStats();
    _stats = result['stats'] ?? {};
    notifyListeners();
  }
}
