import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../data/models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  
  UserModel? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _token != null;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  // Load saved session on app startup
  Future<bool> tryAutoLogin() async {
    _setError(null);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey(AppConstants.keyToken)) {
        return false;
      }
      
      final token = prefs.getString(AppConstants.keyToken);
      final userJson = prefs.getString(AppConstants.keyUser);
      
      if (token == null || userJson == null) {
        return false;
      }

      _token = token;
      _user = UserModel.fromJson(jsonDecode(userJson));
      notifyListeners();
      
      // Optionally fetch fresh user profile from backend to verify token validity
      try {
        final response = await _apiClient.get('/user');
        if (response != null && response['user'] != null) {
          _user = UserModel.fromJson(response['user']);
          await prefs.setString(AppConstants.keyUser, jsonEncode(_user!.toJson()));
          notifyListeners();
        }
      } catch (e) {
        // If getting user fails with unauthorized (401), we might want to logout
        if (e.toString().contains('401') || e.toString().contains('unauthenticated')) {
          await logout();
          return false;
        }
      }
      
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Login action
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/login', {
        'email': email,
        'password': password,
      });

      if (response != null && response['token'] != null) {
        _token = response['token'];
        _user = UserModel.fromJson(response['user']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyToken, _token!);
        await prefs.setString(AppConstants.keyUser, jsonEncode(_user!.toJson()));
        
        _setLoading(false);
        return true;
      }
      throw 'Respons API tidak valid';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Register action
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String nim,
    required String phone,
    required String role,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _apiClient.post('/register', {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
        'nim': nim,
        'phone': phone,
        'role': role, // 'mahasiswa' atau 'pengurus'
      });

      if (response != null && response['token'] != null) {
        _token = response['token'];
        _user = UserModel.fromJson(response['user']);
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyToken, _token!);
        await prefs.setString(AppConstants.keyUser, jsonEncode(_user!.toJson()));
        
        _setLoading(false);
        return true;
      }
      throw 'Respons API tidak valid';
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // Logout action
  Future<void> logout() async {
    _setLoading(true);
    try {
      // call logout on backend (optional, ignore failures)
      await _apiClient.post('/logout', {});
    } catch (_) {}
    
    _token = null;
    _user = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyUser);
    
    _setLoading(false);
  }

  // Clear current error state
  void clearError() {
    _setError(null);
  }
}
