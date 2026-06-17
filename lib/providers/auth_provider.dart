import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/shared_prefs_helper.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  bool _isLoading = false;
  String? _error;
  bool _isLoggedIn = false;
  List<UserModel> _users = [];

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _user?.isAdmin ?? false;
  List<UserModel> get users => _users;

  Future<void> checkLoginStatus() async {
    _isLoggedIn = await SharedPrefsHelper.isLoggedIn();
    if (_isLoggedIn) {
      _user = await _authService.getProfile();
      if (_user == null) {
        _isLoggedIn = false;
        await SharedPrefsHelper.clearAll();
      }
    }
    notifyListeners();
  }

  Future<bool> register(String nama, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _authService.register(nama, email, password);
      _isLoading = false;
      if (result['user'] != null) {
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Registrasi gagal';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Tidak dapat terhubung ke server';
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _authService.login(email, password);
      _isLoading = false;
      if (result['token'] != null) {
        _user = UserModel.fromJson(result['user']);
        _isLoggedIn = true;
        notifyListeners();
        return true;
      } else {
        _error = result['message'] ?? 'Login gagal';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Tidak dapat terhubung ke server';
      notifyListeners();
      return false;
    }
  }

  Future<void> loadProfile() async {
    _user = await _authService.getProfile();
    notifyListeners();
  }

  Future<bool> updateProfile(String nama, {File? foto}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _authService.updateProfile(nama, foto: foto);
      if (result['user'] != null) {
        _user = UserModel.fromJson(result['user']);
        await SharedPrefsHelper.updateProfile(
          nama: _user!.nama,
          fotoProfil: _user!.fotoProfil,
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = 'Gagal memperbarui profil';
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword(String passwordLama, String passwordBaru) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _authService.changePassword(passwordLama, passwordBaru);
      _isLoading = false;
      if (result['message']?.contains('berhasil') == true) {
        notifyListeners();
        return true;
      }
      _error = result['message'] ?? 'Gagal mengubah password';
      notifyListeners();
      return false;
    } catch (e) {
      _isLoading = false;
      _error = 'Tidak dapat terhubung ke server';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await SharedPrefsHelper.clearAll();
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> loadAllUsers() async {
    _users = await _authService.getAllUsers();
    notifyListeners();
  }

  Future<void> deleteUser(int id) async {
    await _authService.deleteUser(id);
    _users.removeWhere((u) => u.idUser == id);
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
