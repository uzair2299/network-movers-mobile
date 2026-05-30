import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:network_mover/config/constants/api_constants.dart';
import 'package:network_mover/features/auth/data/datasource/auth_local_datasource.dart';

class BookingService {
  final http.Client _client;
  final AuthLocalDataSource _localDataSource;

  BookingService({
    http.Client? client,
    AuthLocalDataSource? localDataSource,
  })  : _client = client ?? http.Client(),
        _localDataSource = localDataSource ?? AuthLocalDataSource();

  /// Sends the booking request payload to the backend API.
  /// Returns the parsed JSON response body if successful.
  Future<Map<String, dynamic>?> createBooking(Map<String, dynamic> payload) async {
    final token = await _localDataSource.getToken();
    final uri = Uri.parse('${ApiConstants.baseUrl}/api/v1/mobile/booking');

    try {
      final response = await _client.post(
        uri,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.isNotEmpty) {
          return jsonDecode(response.body) as Map<String, dynamic>;
        }
        return {};
      } else {
        throw Exception('Server returned ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
