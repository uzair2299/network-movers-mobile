import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/constants/storage_constants.dart';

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
}