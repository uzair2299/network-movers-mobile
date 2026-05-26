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

  // Helper method to make API calls with Bearer Token and fallback to static mock data
  Future<List<T>> _getLookupList<T>({
    required String endpointPath,
    required T Function(Map<String, dynamic>) fromJson,
    String? search,
    int page = 0,
    int size = 100, // Fetch a large enough page size to show all options
    String sort = 'name,asc',
    required List<T> fallbackList,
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
      final response = await _client.get(
        uri,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = jsonDecode(response.body);
        if (jsonResponse.containsKey('content')) {
          final List<dynamic> content = jsonResponse['content'] as List<dynamic>;
          return content.map((e) => fromJson(e as Map<String, dynamic>)).toList();
        }
      }
    } catch (_) {
      // Fallback silently to mock data on error/timeout/no network
    }

    // Return the fallback mock list (filtered by search term locally if specified)
    if (search != null && search.isNotEmpty) {
      final query = search.toLowerCase();
      return fallbackList.where((item) {
        if (item is LookupResponse) {
          return item.name.toLowerCase().contains(query) || item.code.toLowerCase().contains(query);
        } else if (item is PropertyTypeResponse) {
          return item.name.toLowerCase().contains(query) || item.code.toLowerCase().contains(query);
        } else if (item is PropertySizeResponse) {
          return item.name.toLowerCase().contains(query) || item.code.toLowerCase().contains(query);
        }
        return true;
      }).toList();
    }
    return fallbackList;
  }

  // 1. Access Restriction Type
  Future<List<LookupResponse>> getAccessRestrictionTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'access-restriction-type',
      fromJson: LookupResponse.fromJson,
      search: search,
      fallbackList: _fallbackAccessRestrictions,
    );
  }

  // 2. Building Access Type
  Future<List<LookupResponse>> getBuildingAccessTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'building-access-type',
      fromJson: LookupResponse.fromJson,
      search: search,
      fallbackList: _fallbackBuildingAccessTypes,
    );
  }

  // 3. Floor Type
  Future<List<LookupResponse>> getFloorTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'floor-type',
      fromJson: LookupResponse.fromJson,
      search: search,
      fallbackList: _fallbackFloorTypes,
    );
  }

  // 4. Occupancy Type
  Future<List<LookupResponse>> getOccupancyTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'occupancy-type',
      fromJson: LookupResponse.fromJson,
      search: search,
      fallbackList: _fallbackOccupancyTypes,
    );
  }

  // 5. Parking Access Type
  Future<List<LookupResponse>> getParkingAccessTypes({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'parking-access-type',
      fromJson: LookupResponse.fromJson,
      search: search,
      fallbackList: _fallbackParkingAccessTypes,
    );
  }

  // 6. Property Category
  Future<List<LookupResponse>> getPropertyCategories({String? search}) async {
    return _getLookupList<LookupResponse>(
      endpointPath: 'property-category',
      fromJson: LookupResponse.fromJson,
      search: search,
      fallbackList: _fallbackPropertyCategories,
    );
  }

  // 7. Property Type
  Future<List<PropertyTypeResponse>> getPropertyTypes({String? search}) async {
    return _getLookupList<PropertyTypeResponse>(
      endpointPath: 'property-type',
      fromJson: PropertyTypeResponse.fromJson,
      search: search,
      fallbackList: _fallbackPropertyTypes,
    );
  }

  // 8. Property Size
  Future<List<PropertySizeResponse>> getPropertySizes({String? search}) async {
    return _getLookupList<PropertySizeResponse>(
      endpointPath: 'property-size',
      fromJson: PropertySizeResponse.fromJson,
      search: search,
      fallbackList: _fallbackPropertySizes,
    );
  }

  // --- STATIC FALLBACK DATASETS ---

  static final List<LookupResponse> _fallbackPropertyCategories = [
    LookupResponse(id: 'cat-1', name: 'Residential', code: 'RES', active: true),
    LookupResponse(id: 'cat-2', name: 'Commercial', code: 'COM', active: true),
    LookupResponse(id: 'cat-3', name: 'Industrial', code: 'IND', active: true),
    LookupResponse(id: 'cat-4', name: 'Storage', code: 'STO', active: true),
  ];

  static final List<PropertyTypeResponse> _fallbackPropertyTypes = [
    // Residential Types
    PropertyTypeResponse(
      id: 'type-res-1',
      name: 'Apartment',
      code: 'APT',
      active: true,
      category: _fallbackPropertyCategories[0],
    ),
    PropertyTypeResponse(
      id: 'type-res-2',
      name: 'Villa',
      code: 'VILLA',
      active: true,
      category: _fallbackPropertyCategories[0],
    ),
    PropertyTypeResponse(
      id: 'type-res-3',
      name: 'Townhouse',
      code: 'TOWN',
      active: true,
      category: _fallbackPropertyCategories[0],
    ),
    PropertyTypeResponse(
      id: 'type-res-4',
      name: 'Compound Villa',
      code: 'COMP_VILLA',
      active: true,
      category: _fallbackPropertyCategories[0],
    ),
    // Commercial Types
    PropertyTypeResponse(
      id: 'type-com-1',
      name: 'Office',
      code: 'OFFICE',
      active: true,
      category: _fallbackPropertyCategories[1],
    ),
    PropertyTypeResponse(
      id: 'type-com-2',
      name: 'Shop',
      code: 'SHOP',
      active: true,
      category: _fallbackPropertyCategories[1],
    ),
    PropertyTypeResponse(
      id: 'type-com-3',
      name: 'Warehouse',
      code: 'WHSE',
      active: true,
      category: _fallbackPropertyCategories[1],
    ),
    PropertyTypeResponse(
      id: 'type-com-4',
      name: 'Showroom',
      code: 'SHOWROOM',
      active: true,
      category: _fallbackPropertyCategories[1],
    ),
    // Industrial Types
    PropertyTypeResponse(
      id: 'type-ind-1',
      name: 'Factory',
      code: 'FACTORY',
      active: true,
      category: _fallbackPropertyCategories[2],
    ),
    PropertyTypeResponse(
      id: 'type-ind-2',
      name: 'Plant',
      code: 'PLANT',
      active: true,
      category: _fallbackPropertyCategories[2],
    ),
    PropertyTypeResponse(
      id: 'type-ind-3',
      name: 'Yard',
      code: 'YARD',
      active: true,
      category: _fallbackPropertyCategories[2],
    ),
    // Storage Types
    PropertyTypeResponse(
      id: 'type-sto-1',
      name: 'Self Storage',
      code: 'SELF_STORAGE',
      active: true,
      category: _fallbackPropertyCategories[3],
    ),
    PropertyTypeResponse(
      id: 'type-sto-2',
      name: 'Locker',
      code: 'LOCKER',
      active: true,
      category: _fallbackPropertyCategories[3],
    ),
    PropertyTypeResponse(
      id: 'type-sto-3',
      name: 'Garage',
      code: 'GARAGE',
      active: true,
      category: _fallbackPropertyCategories[3],
    ),
  ];

  static final List<PropertySizeResponse> _fallbackPropertySizes = [
    // Residential - Apartment Sizes
    PropertySizeResponse(
      id: 'size-apt-1',
      name: 'Studio',
      code: 'STUDIO',
      active: true,
      type: _fallbackPropertyTypes[0],
      unitType: 'UNIT',
    ),
    PropertySizeResponse(
      id: 'size-apt-2',
      name: '1 Bedroom (1BR)',
      code: '1BR',
      active: true,
      type: _fallbackPropertyTypes[0],
      unitType: 'UNIT',
    ),
    PropertySizeResponse(
      id: 'size-apt-3',
      name: '2 Bedroom (2BR)',
      code: '2BR',
      active: true,
      type: _fallbackPropertyTypes[0],
      unitType: 'UNIT',
    ),
    PropertySizeResponse(
      id: 'size-apt-4',
      name: '3 Bedroom (3BR)',
      code: '3BR',
      active: true,
      type: _fallbackPropertyTypes[0],
      unitType: 'UNIT',
    ),
    PropertySizeResponse(
      id: 'size-apt-5',
      name: '4 Bedroom (4BR)',
      code: '4BR',
      active: true,
      type: _fallbackPropertyTypes[0],
      unitType: 'UNIT',
    ),
    PropertySizeResponse(
      id: 'size-apt-6',
      name: '5 Bedroom+ (5BR+)',
      code: '5BR',
      active: true,
      type: _fallbackPropertyTypes[0],
      unitType: 'UNIT',
    ),

    // Residential - Villa Sizes
    PropertySizeResponse(
      id: 'size-vla-1',
      name: '2 Bedroom Villa',
      code: 'VILLA_2B',
      active: true,
      type: _fallbackPropertyTypes[1],
      unitType: 'SQFT',
    ),
    PropertySizeResponse(
      id: 'size-vla-2',
      name: '3 Bedroom Villa',
      code: 'VILLA_3B',
      active: true,
      type: _fallbackPropertyTypes[1],
      unitType: 'SQFT',
    ),
    PropertySizeResponse(
      id: 'size-vla-3',
      name: '4 Bedroom Villa',
      code: 'VILLA_4B',
      active: true,
      type: _fallbackPropertyTypes[1],
      unitType: 'SQFT',
    ),
    PropertySizeResponse(
      id: 'size-vla-4',
      name: '5 Bedroom+ Villa',
      code: 'VILLA_5B',
      active: true,
      type: _fallbackPropertyTypes[1],
      unitType: 'SQFT',
    ),

    // Commercial - Office Sizes
    PropertySizeResponse(
      id: 'size-off-1',
      name: 'Small (Under 500 SQFT)',
      code: 'OFF_SMALL',
      active: true,
      type: _fallbackPropertyTypes[4],
      unitType: 'SQFT',
    ),
    PropertySizeResponse(
      id: 'size-off-2',
      name: 'Medium (500 - 1500 SQFT)',
      code: 'OFF_MED',
      active: true,
      type: _fallbackPropertyTypes[4],
      unitType: 'SQFT',
    ),
    PropertySizeResponse(
      id: 'size-off-3',
      name: 'Large (1500 - 4000 SQFT)',
      code: 'OFF_LARGE',
      active: true,
      type: _fallbackPropertyTypes[4],
      unitType: 'SQFT',
    ),
    PropertySizeResponse(
      id: 'size-off-4',
      name: 'Full Floor Office',
      code: 'OFF_FULL_FLOOR',
      active: true,
      type: _fallbackPropertyTypes[4],
      unitType: 'SQFT',
    ),
  ];

  static final List<LookupResponse> _fallbackOccupancyTypes = [
    LookupResponse(id: 'occ-1', name: 'Owner Occupied', code: 'OWNER', active: true),
    LookupResponse(id: 'occ-2', name: 'Tenant Occupied', code: 'TENANT', active: true),
    LookupResponse(id: 'occ-3', name: 'Vacant', code: 'VACANT', active: true),
    LookupResponse(id: 'occ-4', name: 'Under Renovation', code: 'RENOVATION', active: true),
    LookupResponse(id: 'occ-5', name: 'Moving Out', code: 'MOVING_OUT', active: true),
    LookupResponse(id: 'occ-6', name: 'New Move-In', code: 'NEW_MOVE_IN', active: true),
  ];

  static final List<LookupResponse> _fallbackFloorTypes = [
    LookupResponse(id: 'flr-1', name: 'Ground Floor', code: 'GF', active: true),
    LookupResponse(id: 'flr-2', name: 'Mezzanine', code: 'MEZZANINE', active: true),
    LookupResponse(id: 'flr-3', name: '1st Floor', code: '1F', active: true),
    LookupResponse(id: 'flr-4', name: '2nd Floor', code: '2F', active: true),
    LookupResponse(id: 'flr-5', name: '3rd Floor', code: '3F', active: true),
    LookupResponse(id: 'flr-6', name: '4th+ Floor', code: '4F_PLUS', active: true),
    LookupResponse(id: 'flr-7', name: 'Penthouse', code: 'PENTHOUSE', active: true),
  ];

  static final List<LookupResponse> _fallbackBuildingAccessTypes = [
    LookupResponse(id: 'bld-1', name: 'Elevator Available', code: 'ELEVATOR', active: true),
    LookupResponse(id: 'bld-2', name: 'Service Elevator Available', code: 'SERVICE_ELEV', active: true),
    LookupResponse(id: 'bld-3', name: 'Freight Elevator Available', code: 'FREIGHT_ELEV', active: true),
    LookupResponse(id: 'bld-4', name: 'No Elevator', code: 'NO_ELEVATOR', active: true),
    LookupResponse(id: 'bld-5', name: 'Partial Elevator Access', code: 'PARTIAL_ELEV', active: true),
  ];

  static final List<LookupResponse> _fallbackParkingAccessTypes = [
    LookupResponse(id: 'prk-1', name: 'Direct Loading Zone', code: 'DIRECT_ZONE', active: true),
    LookupResponse(id: 'prk-2', name: 'Basement Parking', code: 'BASEMENT', active: true),
    LookupResponse(id: 'prk-3', name: 'Outdoor Parking', code: 'OUTDOOR', active: true),
    LookupResponse(id: 'prk-4', name: 'Roadside Parking', code: 'ROADSIDE', active: true),
    LookupResponse(id: 'prk-5', name: 'Loading Bay Available', code: 'LOAD_BAY', active: true),
    LookupResponse(id: 'prk-6', name: 'Far Parking (50m+)', code: 'FAR_PARK', active: true),
    LookupResponse(id: 'prk-7', name: 'Very Far Parking (100m+)', code: 'VERY_FAR_PARK', active: true),
  ];

  static final List<LookupResponse> _fallbackAccessRestrictions = [
    LookupResponse(id: 'rst-1', name: 'No Restriction', code: 'NO_RESTRICTION', active: true),
    LookupResponse(id: 'rst-2', name: 'Security Approval Required', code: 'SEC_APPROVAL', active: true),
    LookupResponse(id: 'rst-3', name: 'Key/Card Required', code: 'KEY_CARD', active: true),
    LookupResponse(id: 'rst-4', name: 'Elevator Booking Required', code: 'ELEV_BOOKING', active: true),
    LookupResponse(id: 'rst-5', name: 'Move Permit Required', code: 'MOVE_PERMIT', active: true),
    LookupResponse(id: 'rst-6', name: 'Time Restricted Access', code: 'TIME_RESTRICT', active: true),
  ];
}
