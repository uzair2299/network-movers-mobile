import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../config/constants/api_constants.dart';
import '../dto/login_response_dto.dart';

class AuthRemoteDataSource {
  final http.Client client;

  AuthRemoteDataSource({http.Client? client}) : client = client ?? http.Client();

  Future<LoginResponseDto> login(String username, String password) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/api/v1/auth/login');

    final response = await client.post(
      url,
      headers: {
        'accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
      return LoginResponseDto.fromJson(jsonResponse);
    } else {
      // Decode server error message if available
      String errorMessage = 'Failed to login. Please try again.';
      try {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        if (jsonResponse.containsKey('message')) {
          errorMessage = jsonResponse['message'] as String;
        } else if (jsonResponse.containsKey('error')) {
          errorMessage = jsonResponse['error'] as String;
        }
      } catch (_) {
        // Fallback if response is not JSON
        if (response.body.isNotEmpty) {
          errorMessage = response.body;
        }
      }
      throw Exception(errorMessage);
    }
  }
}