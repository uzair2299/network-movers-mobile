import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/constants/storage_constants.dart';
import '../dto/login_response_dto.dart';

class AuthLocalDataSource {
  // Save auth token
  Future<bool> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(StorageConstants.tokenKey, token);
  }

  // Retrieve auth token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(StorageConstants.tokenKey);
  }

  // Clear auth token (on logout)
  Future<bool> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(StorageConstants.tokenKey);
  }

  // Save user profile details
  Future<bool> saveUser(LoginResponseDto user) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(StorageConstants.userKey, jsonEncode(user.toJson()));
  }

  // Retrieve user profile details
  Future<LoginResponseDto?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(StorageConstants.userKey);
    if (userJson == null) return null;
    try {
      final Map<String, dynamic> userMap = jsonDecode(userJson);
      return LoginResponseDto.fromJson(userMap);
    } catch (_) {
      return null;
    }
  }

  // Clear user profile details
  Future<bool> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.remove(StorageConstants.userKey);
  }
}