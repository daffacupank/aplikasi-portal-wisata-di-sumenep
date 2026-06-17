import 'package:flutter/material.dart';
import '../models/destinasi_model.dart';
import '../services/favorit_service.dart';

class FavoritProvider extends ChangeNotifier {
  final FavoritService _service = FavoritService();
  List<DestinasiModel> _favoritList = [];
  bool _isLoading = false;

  List<DestinasiModel> get favoritList => _favoritList;
  bool get isLoading => _isLoading;

  Future<void> loadFavorit() async {
    _isLoading = true;
    notifyListeners();
    _favoritList = await _service.getFavorit();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addFavorit(int idDestinasi) async {
    try {
      await _service.addFavorit(idDestinasi);
      await loadFavorit();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> removeFavorit(int id) async {
    await _service.removeFavorit(id);
    _favoritList.removeWhere((d) => d.idFavorit == id);
    notifyListeners();
  }

  Future<void> removeFavoritByDestinasi(int idDestinasi) async {
    await _service.removeFavoritByDestinasi(idDestinasi);
    _favoritList.removeWhere((d) => d.idDestinasi == idDestinasi);
    notifyListeners();
  }

  Future<Map<String, dynamic>> checkFavorit(int idDestinasi) async {
    return await _service.checkFavorit(idDestinasi);
  }

  bool isFavorit(int idDestinasi) {
    return _favoritList.any((d) => d.idDestinasi == idDestinasi);
  }
}
