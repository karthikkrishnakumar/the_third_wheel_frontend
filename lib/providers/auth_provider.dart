import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _token != null && _user != null;

  AuthProvider() {
    _loadStoredAuth();
  }

  Future<void> _loadStoredAuth() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.tokenKey);
      final userData = prefs.getString(AppConstants.userKey);

      if (token != null && userData != null) {
        _token = token;
        _user = User.fromJson(jsonDecode(userData));
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading stored auth: $e');
    }
  }

  Future<void> _saveAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_token != null) {
        await prefs.setString(AppConstants.tokenKey, _token!);
      }
      if (_user != null) {
        await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));
      }
    } catch (e) {
      debugPrint('Error saving auth data: $e');
    }
  }

  Future<void> _clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.tokenKey);
      await prefs.remove(AppConstants.userKey);
    } catch (e) {
      debugPrint('Error clearing auth data: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.loginEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _token = data['token'];
        _user = User.fromJson(data['user']);
        await _saveAuthData();
        _setLoading(false);
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.authError);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String userType = AppConstants.endUser,
    String? department,
    int? stressLevel,
    List<String>? preferredTopics,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final body = <String, dynamic>{
        'username': username,
        'email': email,
        'password': password,
        'firstName': firstName,
        'lastName': lastName,
        'userType': userType,
      };

      if (userType == AppConstants.employee && department != null) {
        body['department'] = department;
      }

      if (userType == AppConstants.endUser) {
        body['stressLevel'] = stressLevel ?? 5;
        body['preferredTopics'] = preferredTopics ?? <String>[];
      }

      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.registerEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        _token = data['token'];
        _user = User.fromJson(data['user']);
        await _saveAuthData();
        _setLoading(false);
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      _setLoading(false);
      return false;
    }
  }

  Future<bool> verifyToken() async {
    if (_token == null) return false;

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.verifyEndpoint}'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _user = User.fromJson(data['user']);
        await _saveAuthData();
        return true;
      } else {
        await logout();
        return false;
      }
    } catch (e) {
      await logout();
      return false;
    }
  }

  Future<void> logout() async {
    if (_token != null) {
      try {
        await http.post(
          Uri.parse('${AppConstants.baseUrl}${AppConstants.logoutEndpoint}'),
          headers: {
            'Authorization': 'Bearer $_token',
            'Content-Type': 'application/json',
          },
        );
      } catch (e) {
        debugPrint('Error during logout: $e');
      }
    }

    _user = null;
    _token = null;
    await _clearAuthData();
    notifyListeners();
  }

  Future<bool> updateProfile({
    String? firstName,
    String? lastName,
    String? avatar,
    int? stressLevel,
    List<String>? preferredTopics,
    String? department,
  }) async {
    if (_token == null || _user == null) return false;

    _setLoading(true);
    _clearError();

    try {
      final body = <String, dynamic>{};
      if (firstName != null) body['firstName'] = firstName;
      if (lastName != null) body['lastName'] = lastName;
      if (avatar != null) body['avatar'] = avatar;
      if (stressLevel != null) body['stressLevel'] = stressLevel;
      if (preferredTopics != null) body['preferredTopics'] = preferredTopics;
      if (department != null) body['department'] = department;

      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}${AppConstants.profileEndpoint}'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _user = User.fromJson(data['user']);
        await _saveAuthData();
        _setLoading(false);
        return true;
      } else {
        final errorData = jsonDecode(response.body);
        _setError(errorData['error'] ?? AppConstants.serverError);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(AppConstants.networkError);
      _setLoading(false);
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
} 