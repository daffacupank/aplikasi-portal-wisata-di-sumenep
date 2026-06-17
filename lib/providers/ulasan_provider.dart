import 'package:flutter/material.dart';
import '../models/ulasan_model.dart';
import '../services/ulasan_service.dart';

class UlasanProvider extends ChangeNotifier {
  final UlasanService _service = UlasanService();
  List<UlasanModel> _ulasanList = [];
  List<UlasanModel> _allUlasan = [];
  bool _isLoading = false;

  List<UlasanModel> get ulasanList => _ulasanList;
  List<UlasanModel> get allUlasan => _allUlasan;
  bool get isLoading => _isLoading;

  Future<void> loadUlasan(int idDestinasi) async {
    _isLoading = true;
    notifyListeners();
    _ulasanList = await _service.getUlasanByDestinasi(idDestinasi);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createUlasan(int idDestinasi, int rating, String komentar) async {
    try {
      await _service.createUlasan(idDestinasi, rating, komentar);
      await loadUlasan(idDestinasi);
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> deleteUlasan(int id, int idDestinasi) async {
    await _service.deleteUlasan(id);
    await loadUlasan(idDestinasi);
  }

  Future<void> loadAllUlasan() async {
    _isLoading = true;
    notifyListeners();
    _allUlasan = await _service.getAllUlasan();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> deleteUlasanAdmin(int id) async {
    await _service.deleteUlasan(id);
    _allUlasan.removeWhere((u) => u.idUlasan == id);
    notifyListeners();
  }
}
