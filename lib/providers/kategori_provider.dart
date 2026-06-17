import 'package:flutter/material.dart';
import '../models/kategori_model.dart';
import '../services/kategori_service.dart';

class KategoriProvider extends ChangeNotifier {
  final KategoriService _service = KategoriService();
  List<KategoriModel> _kategoriList = [];
  bool _isLoading = false;

  List<KategoriModel> get kategoriList => _kategoriList;
  bool get isLoading => _isLoading;

  Future<void> loadKategori() async {
    _isLoading = true;
    notifyListeners();
    _kategoriList = await _service.getAllKategori();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createKategori(String nama) async {
    try {
      await _service.createKategori(nama);
      await loadKategori();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> updateKategori(int id, String nama) async {
    await _service.updateKategori(id, nama);
    await loadKategori();
  }

  Future<void> deleteKategori(int id) async {
    await _service.deleteKategori(id);
    _kategoriList.removeWhere((k) => k.idKategori == id);
    notifyListeners();
  }
}
