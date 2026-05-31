import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:network_mover/config/constants/api_constants.dart';
import 'package:network_mover/features/auth/data/datasource/auth_local_datasource.dart';
import 'package:network_mover/features/booking/data/models/lookup_response.dart';

class LookupService {
  final http.Client _client;
  final AuthLocalDataSource _localDataSource;

  LookupService({
    http.Client? client,
    AuthLocalDataSource? localDataSource,
  })  : _client = client ?? http.Client(),
        _localDataSource = localDataSource ?? AuthLocalDataSource();

  // Helper method to make API calls with Bearer Token
  Future<List<T>> _getLookupList<T>({
    required String endpointPath,
    required T Function(Map<String, dynamic>) fromJson,
    String? search,
    int page = 0,
    int size = 2000, // Fetch a large enough page size to show all options
    String sort = 'name,asc',
  }) async {
    final token = await _localDataSource.getToken();
    final queryParams = {
      'page': page.toString(),
      'size': size.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      'sort': sort,
    };

    final uri = Uri.parse('${ApiConstants.baseUrl}/api/v1/mobile/$endpointPath')
        .replace(queryParameters: queryParams);

    try {
      print('DEBUG: GET request to $uri');
      final response = await _client.get(
        uri,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      print('DEBUG: Response code for $endpointPath: ${response.statusCode}');
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        if (jsonResponse.containsKey('content')) {
          final List<dynamic> content = jsonResponse['content'] as List<dynamic>;
          return content.map((e) => fromJson(e as Map<String, dynamic>)).toList();
        } else {
          print('DEBUG: No "content" key found in response for $endpointPath. Body: ${response.body}');
        }
      } else {
        print('DEBUG: HTTP ${response.statusCode} error for $endpointPath. Body: ${response.body}');
        if (response.statusCode == 401) {
          throw Exception('Unauthorized: token may be missing or expired for $endpointPath');
        }
      }
    } catch (e, stack) {
      print('DEBUG: Exception in _getLookupList for $endpointPath: $e');
      print(stack);
      rethrow;
    }
    return const [];
  }

  // 1. Access Restriction Type
  Future<List<LookupResponse>> getAccessRestrictionTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'access-restriction-type',
      fromJson: LookupResponse.fromJson,
      search: search,
    );
  }

  // 2. Building Access Type
  Future<List<LookupResponse>> getBuildingAccessTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'building-access-type',
      fromJson: LookupResponse.fromJson,
      search: search,
    );
  }

  // 3. Floor Type
  Future<List<LookupResponse>> getFloorTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'floor-type',
      fromJson: LookupResponse.fromJson,
      search: search,
    );
  }

  // 5. Parking Access Type
  Future<List<LookupResponse>> getParkingAccessTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'parking-access-type',
      fromJson: LookupResponse.fromJson,
      search: search,
    );
  }

  // 6. Property Category
  Future<List<LookupResponse>> getPropertyCategories({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'property-category',
      fromJson: LookupResponse.fromJson,
      search: search,
    );
  }

  // 7. Property Type
  Future<List<PropertyTypeResponse>> getPropertyTypes({String? search}) async {
    return _getLookupList<PropertyTypeResponse>(
      endpointPath: 'property-type',
      fromJson: PropertyTypeResponse.fromJson,
      search: search,
    );
  }

  // 7b. Property Type by Category (returns flat JSON array)
  Future<List<PropertyTypeResponse>> getPropertyTypesByCategory(String categoryId) async {
    final token = await _localDataSource.getToken();
    final uri = Uri.parse('${ApiConstants.baseUrl}/api/v1/mobile/property-type/category/$categoryId');

    try {
      print('DEBUG: GET request to $uri');
      final response = await _client.get(
        uri,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      print('DEBUG: Response code for property-type/category/$categoryId: ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        return jsonResponse.map((e) => PropertyTypeResponse.fromJson(e as Map<String, dynamic>)).toList();
      } else {
        print('DEBUG: HTTP ${response.statusCode} error for property-type/category/$categoryId. Body: ${response.body}');
        if (response.statusCode == 401) {
          throw Exception('Unauthorized: token may be missing or expired for property-type/category/$categoryId');
        }
      }
    } catch (e, stack) {
      print('DEBUG: Exception in getPropertyTypesByCategory for categoryId $categoryId: $e');
      print(stack);
      rethrow;
    }
    return const [];
  }

  // 8. Property Size
  Future<List<PropertySizeResponse>> getPropertySizes({String? search}) async {
    return _getLookupList<PropertySizeResponse>(
      endpointPath: 'property-size',
      fromJson: PropertySizeResponse.fromJson,
      search: search,
    );
  }
}
