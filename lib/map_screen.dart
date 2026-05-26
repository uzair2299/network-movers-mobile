import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:network_mover/core/widgets/app_button.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;

  // Google Maps API Key
  final String _googleApiKey = 'AIzaSyCYjI5sENVXuAnuWK7H0AQm0sq4VSlpBtU';

  // Starting location: Lahore, Pakistan
  static const LatLng _defaultLocation = LatLng(31.5204, 74.3587);

  // Step 1: Pickup details
  LatLng? _pickupLocation;
  String _pickupAddress = '';

  // Step 2: Destination details
  LatLng? _dropoffLocation;
  String _dropoffAddress = '';

  // Current wizard step: 1 = Pickup, 2 = Destination, 3 = Confirmation
  int _currentStep = 1;

  // Scheduling variables
  String _selectedScheduleOption = 'instant'; // 'instant' or 'scheduled'
  String _selectedDateText = 'Tomorrow';
  String _selectedHourText = '10';
  String _selectedMinuteText = '00';

  // Search variables
  final _searchController = TextEditingController();
  List<dynamic> _autocompleteResults = [];
  bool _argsChecked = false;

  // Map markers and polylines
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  // Location service status
  bool _myLocationEnabled = false;

  // Route stats
  double _distanceKm = 0.0;
  double _distanceMiles = 0.0;
  int _durationMinutes = 0;

  // Loading indicator for API calls
  bool _isLoading = false;

  // Popular Lahori Locations (Local fallback presets in case of API issues)
  final List<Map<String, dynamic>> _localPresets = [
    {
      'name': 'Gulberg Main Boulevard, Lahore',
      'lat': 31.5204,
      'lng': 74.3587,
      'desc': 'Commercial & residential hub'
    },
    {
      'name': 'DHA Phase 5, Lahore',
      'lat': 31.4682,
      'lng': 74.4093,
      'desc': 'Defence Housing Authority'
    },
    {
      'name': 'Lahore Fort (Shahi Qila)',
      'lat': 31.5878,
      'lng': 74.3142,
      'desc': 'Historic landmark, Walled City'
    },
    {
      'name': 'Badshahi Mosque, Lahore',
      'lat': 31.5882,
      'lng': 74.3096,
      'desc': 'Mughal era mosque, Walled City'
    },
    {
      'name': 'Bahria Town, Lahore',
      'lat': 31.3697,
      'lng': 74.1853,
      'desc': 'Premium gated community'
    },
    {
      'name': 'Model Town Park, Lahore',
      'lat': 31.4805,
      'lng': 74.3259,
      'desc': 'Central recreational park area'
    },
    {
      'name': 'Allama Iqbal International Airport',
      'lat': 31.5216,
      'lng': 74.4036,
      'desc': 'Lahore Airport Terminal'
    },
    {
      'name': 'Johar Town (Emporium Mall), Lahore',
      'lat': 31.4676,
      'lng': 74.2662,
      'desc': 'Major residential area & shopping mall'
    },
  ];

  // Dark Map Style JSON to match obsidian aesthetic
  final String _darkMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [{"color": "#0e1428"}]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#93c5fd"}]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [{"color": "#070b19"}]
    },
    {
      "featureType": "administrative.country",
      "elementType": "geometry.stroke",
      "stylers": [{"color": "#1e3a8a"}]
    },
    {
      "featureType": "landscape.natural",
      "elementType": "geometry",
      "stylers": [{"color": "#070b19"}]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [{"color": "#0e1428"}]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#60a5fa"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [{"color": "#1e293b"}]
    },
    {
      "featureType": "road",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#94a3b8"}]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [{"color": "#2563eb"}]
    },
    {
      "featureType": "road.highway",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#f8fafc"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [{"color": "#060913"}]
    }
  ]
  ''';

  @override
  void initState() {
    super.initState();
    _checkLocationPermission();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_argsChecked) {
      _argsChecked = true;
      final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args.containsKey('prefilledDropoff')) {
        final prefilled = args['prefilledDropoff'] as String;
        setState(() {
          _currentStep = 2; // Jump directly to Destination step
        });
        _searchController.text = prefilled;
        _searchAutocomplete(prefilled);
      }
    }
  }

  // Request location permissions
  Future<void> _checkLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) return;

    setState(() {
      _myLocationEnabled = true;
    });
  }

  // Zoom to device current location
  Future<void> _zoomToCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final latLng = LatLng(position.latitude, position.longitude);

      _mapController?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: latLng, zoom: 15),
        ),
      );

      setState(() {
        _isLoading = true;
      });

      // Reverse geocode to get actual address name
      final address = await _reverseGeocode(latLng);

      setState(() {
        _isLoading = false;
        if (_currentStep == 1) {
          _pickupLocation = latLng;
          _pickupAddress = address;
        } else if (_currentStep == 2) {
          _dropoffLocation = latLng;
          _dropoffAddress = address;
        }
        _updateMarkers();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('📍 Location set: $address'),
          backgroundColor: const Color(0xFF2563EB),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to retrieve location: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Set map style on controller ready
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    _mapController?.setMapStyle(_darkMapStyle);
  }

  // Handle map tapping to drop pins
  void _handleMapTap(LatLng tappedPoint) async {
    if (_currentStep == 3) return; // Map is read-only during route confirmation step

    setState(() {
      _isLoading = true;
    });

    final address = await _reverseGeocode(tappedPoint);

    setState(() {
      _isLoading = false;
      if (_currentStep == 1) {
        _pickupLocation = tappedPoint;
        _pickupAddress = address;
      } else if (_currentStep == 2) {
        _dropoffLocation = tappedPoint;
        _dropoffAddress = address;
      }
      _updateMarkers();
    });
  }

  // Update map markers
  void _updateMarkers() {
    final markersList = <Marker>{};

    if (_pickupLocation != null) {
      markersList.add(
        Marker(
          markerId: const MarkerId('pickup_marker'),
          position: _pickupLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(
            title: 'Pickup Location',
            snippet: _pickupAddress,
          ),
        ),
      );
    }

    if (_dropoffLocation != null) {
      markersList.add(
        Marker(
          markerId: const MarkerId('dropoff_marker'),
          position: _dropoffLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Destination Location',
            snippet: _dropoffAddress,
          ),
        ),
      );
    }

    setState(() {
      _markers = markersList;
    });
  }

  Future<String> _reverseGeocode(LatLng position) async {
    final url = 'https://maps.googleapis.com/maps/api/geocode/json?latlng=${position.latitude},${position.longitude}&key=$_googleApiKey';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          return data['results'][0]['formatted_address'] as String;
        }
      }
    } catch (_) {}

    // Fallback: Find the closest local preset location to give a human readable location instead of coords
    double minDistance = double.infinity;
    Map<String, dynamic> closestPreset = _localPresets[0];

    for (final preset in _localPresets) {
      final double lat1 = position.latitude;
      final double lon1 = position.longitude;
      final double lat2 = preset['lat'] as double;
      final double lon2 = preset['lng'] as double;
      
      final double dist = Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
      if (dist < minDistance) {
        minDistance = dist;
        closestPreset = preset;
      }
    }

    final double distanceKm = minDistance / 1000.0;
    if (distanceKm < 0.5) {
      return closestPreset['name'] as String;
    } else {
      // Return a human readable address description based on the closest landmark/area
      final String presetName = closestPreset['name'].toString().split(',')[0];
      return 'Near $presetName (~${distanceKm.toStringAsFixed(1)} km away)';
    }
  }

  // Google Places Autocomplete API search
  Future<void> _searchAutocomplete(String query) async {
    if (query.isEmpty) {
      setState(() {
        _autocompleteResults = [];
      });
      return;
    }

    final url = 'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=${Uri.encodeComponent(query)}&key=$_googleApiKey&location=${_defaultLocation.latitude},${_defaultLocation.longitude}&radius=50000&components=country:pk';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'OK') {
          setState(() {
            _autocompleteResults = data['predictions'] as List<dynamic>;
          });
          return;
        }
      }
    } catch (_) {}

    // Fallback: Filter local Lahori preset lists in case Google Places fails/is blocked
    setState(() {
      _autocompleteResults = _localPresets
          .where((loc) => loc['name'].toString().toLowerCase().contains(query.toLowerCase()))
          .map((loc) => {
                'description': loc['name'],
                'place_id': 'local_${loc['lat']}_${loc['lng']}',
                'structured_formatting': {
                  'main_text': loc['name'].split(',')[0],
                  'secondary_text': loc['desc']
                }
              })
          .toList();
    });
  }

  // Handle Autocomplete Item Selection
  Future<void> _handleSelection(dynamic prediction) async {
    final String description = prediction['description'] as String;
    final String placeId = prediction['place_id'] as String;

    LatLng selectedLatLng;
    setState(() {
      _isLoading = true;
      _searchController.clear();
      _autocompleteResults = [];
    });

    // Check if it is a local fallback prediction
    if (placeId.startsWith('local_')) {
      final parts = placeId.split('_');
      selectedLatLng = LatLng(double.parse(parts[1]), double.parse(parts[2]));
    } else {
      // Query Google Place Details API to get latitude and longitude
      final url = 'https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&fields=geometry&key=$_googleApiKey';
      try {
        final response = await http.get(Uri.parse(url));
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['status'] == 'OK') {
            final lat = data['result']['geometry']['location']['lat'] as double;
            final lng = data['result']['geometry']['location']['lng'] as double;
            selectedLatLng = LatLng(lat, lng);
          } else {
            throw Exception();
          }
        } else {
          throw Exception();
        }
      } catch (_) {
        // Find in local presets if details API fails
        final match = _localPresets.firstWhere(
          (loc) => loc['name'] == description,
          orElse: () => _localPresets[0],
        );
        selectedLatLng = LatLng(match['lat'] as double, match['lng'] as double);
      }
    }

    setState(() {
      _isLoading = false;
      if (_currentStep == 1) {
        _pickupLocation = selectedLatLng;
        _pickupAddress = description;
      } else if (_currentStep == 2) {
        _dropoffLocation = selectedLatLng;
        _dropoffAddress = description;
      }
      _updateMarkers();
    });

    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: selectedLatLng, zoom: 15),
      ),
    );

    // Auto-advance to next step to reduce friction and allow fast actions
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        _nextStep();
      }
    });
  }

  // Fetch actual routes and stats (Step 3: Route Confirmation)
  Future<void> _fetchRouteAndStats() async {
    if (_pickupLocation == null || _dropoffLocation == null) return;

    setState(() {
      _isLoading = true;
    });

    final String origin = '${_pickupLocation!.latitude},${_pickupLocation!.longitude}';
    final String destination = '${_dropoffLocation!.latitude},${_dropoffLocation!.longitude}';
    final url = 'https://maps.googleapis.com/maps/api/directions/json?origin=$origin&destination=$destination&key=$_googleApiKey';

    List<LatLng> routePoints = [];
    double distanceKm = 0.0;
    int durationMin = 0;

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final leg = route['legs'][0];

          // Parse distance & duration from API response
          final int distanceMeters = leg['distance']['value'] as int;
          final int durationSeconds = leg['duration']['value'] as int;

          distanceKm = distanceMeters / 1000.0;
          durationMin = (durationSeconds / 60.0).round();

          // Decode polyline points
          final String encodedPoly = route['overview_polyline']['points'] as String;
          routePoints = _decodePolyline(encodedPoly);
        } else {
          final String errMsg = data['error_message'] ?? 'Status: ${data['status']}';
          throw Exception(errMsg);
        }
      } else {
        throw Exception('HTTP status code: ${response.statusCode}');
      }
    } catch (e) {
      final String cleanError = e.toString().replaceAll('Exception: ', '');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Directions API Error: $cleanError. Using fallback grid route.'),
            backgroundColor: Colors.orangeAccent,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 8),
          ),
        );
      }
      // Fallback routing algorithm: Generate simulated road turns and compute Haversine distance
      routePoints = _generateFallbackRoadRoute(_pickupLocation!, _dropoffLocation!);
      
      // Calculate path sum in meters
      double distanceSum = 0.0;
      for (int i = 0; i < routePoints.length - 1; i++) {
        distanceSum += Geolocator.distanceBetween(
          routePoints[i].latitude,
          routePoints[i].longitude,
          routePoints[i + 1].latitude,
          routePoints[i + 1].longitude,
        );
      }

      distanceKm = distanceSum / 1000.0;
      // City driving average speed of 40 km/h: (Distance / 40) * 60 minutes
      durationMin = (distanceKm * 1.5).round().clamp(5, 300);
    }

    setState(() {
      _isLoading = false;
      _distanceKm = distanceKm;
      _distanceMiles = distanceKm * 0.621371;
      _durationMinutes = durationMin;
      _polylines = {
        Polyline(
          polylineId: const PolylineId('route_line'),
          points: routePoints,
          color: const Color(0xFF3B82F6),
          width: 5,
          geodesic: true,
          jointType: JointType.round,
        ),
      };
      
      // Update markers to include route labels
      _markers = {
        Marker(
          markerId: const MarkerId('pickup_marker'),
          position: _pickupLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(title: 'Pickup', snippet: _pickupAddress),
        ),
        Marker(
          markerId: const MarkerId('dropoff_marker'),
          position: _dropoffLocation!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: 'Destination', snippet: _dropoffAddress),
        ),
      };
    });

    // Zoom map out to fit both pins
    _fitMapToMarkers();
  }

  // Generates simulated road turns instead of a direct straight line
  List<LatLng> _generateFallbackRoadRoute(LatLng start, LatLng end) {
    List<LatLng> points = [];
    points.add(start);

    // Create 3 grid checkpoints mimicking street corners in a typical grid layout
    double latDiff = end.latitude - start.latitude;
    double lngDiff = end.longitude - start.longitude;

    // Corner 1: Walk horizontally along longitude grid
    points.add(LatLng(start.latitude, start.longitude + (lngDiff * 0.45)));
    // Corner 2: Walk vertically along latitude grid
    points.add(LatLng(start.latitude + (latDiff * 0.7), start.longitude + (lngDiff * 0.45)));
    // Corner 3: Turn again horizontally
    points.add(LatLng(start.latitude + (latDiff * 0.7), end.longitude));
    
    points.add(end);
    return points;
  }

  // Decodes Google encoded polyline format string to List<LatLng>
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  // Zoom camera to display both markers
  void _fitMapToMarkers() {
    if (_pickupLocation == null || _dropoffLocation == null) return;

    double minLat = _pickupLocation!.latitude < _dropoffLocation!.latitude ? _pickupLocation!.latitude : _dropoffLocation!.latitude;
    double maxLat = _pickupLocation!.latitude > _dropoffLocation!.latitude ? _pickupLocation!.latitude : _dropoffLocation!.latitude;
    double minLng = _pickupLocation!.longitude < _dropoffLocation!.longitude ? _pickupLocation!.longitude : _dropoffLocation!.longitude;
    double maxLng = _pickupLocation!.longitude > _dropoffLocation!.longitude ? _pickupLocation!.longitude : _dropoffLocation!.longitude;

    LatLngBounds bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    _mapController?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  void _showDateTimePickerBottomSheet() {
    final List<String> dateOptions = ['Today', 'Tomorrow', 'In 2 days', 'In 3 days', 'In 4 days', 'In 5 days', 'In 6 days'];
    final List<String> hourOptions = List.generate(24, (i) => i.toString().padLeft(2, '0'));
    final List<String> minuteOptions = ['00', '15', '30', '45'];

    // Find current indices
    int initialDateIndex = dateOptions.indexOf(_selectedDateText).clamp(0, dateOptions.length - 1);
    int initialHourIndex = hourOptions.indexOf(_selectedHourText).clamp(0, hourOptions.length - 1);
    int initialMinuteIndex = minuteOptions.indexOf(_selectedMinuteText).clamp(0, minuteOptions.length - 1);

    String localDateText = _selectedDateText;
    String localHourText = _selectedHourText;
    String localMinuteText = _selectedMinuteText;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBottomSheetState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Color(0xFF0E1428),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
                border: Border(
                  top: BorderSide(color: Colors.white10, width: 1.5),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Close Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Date and time',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded, color: Colors.white70, size: 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Horizontal line separators inside selectors
                  SizedBox(
                    height: 160,
                    child: Stack(
                      children: [
                        // Center Highlight Bars
                        Center(
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              border: Border.symmetric(
                                horizontal: BorderSide(
                                  color: Colors.white.withOpacity(0.12),
                                  width: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),

                        Row(
                          children: [
                            // Date Column Selector
                            Expanded(
                              flex: 3,
                              child: ListWheelScrollView.useDelegate(
                                itemExtent: 40,
                                diameterRatio: 1.2,
                                physics: const FixedExtentScrollPhysics(),
                                controller: FixedExtentScrollController(initialItem: initialDateIndex),
                                onSelectedItemChanged: (index) {
                                  setBottomSheetState(() {
                                    localDateText = dateOptions[index];
                                  });
                                },
                                childDelegate: ListWheelChildBuilderDelegate(
                                  childCount: dateOptions.length,
                                  builder: (context, index) {
                                    final isSelected = localDateText == dateOptions[index];
                                    return Center(
                                      child: Text(
                                        dateOptions[index],
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.white38,
                                          fontSize: 15,
                                          fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                            // Hour Column Selector
                            Expanded(
                              flex: 2,
                              child: ListWheelScrollView.useDelegate(
                                itemExtent: 40,
                                diameterRatio: 1.2,
                                physics: const FixedExtentScrollPhysics(),
                                controller: FixedExtentScrollController(initialItem: initialHourIndex),
                                onSelectedItemChanged: (index) {
                                  setBottomSheetState(() {
                                    localHourText = hourOptions[index];
                                  });
                                },
                                childDelegate: ListWheelChildBuilderDelegate(
                                  childCount: hourOptions.length,
                                  builder: (context, index) {
                                    final isSelected = localHourText == hourOptions[index];
                                    return Center(
                                      child: Text(
                                        hourOptions[index],
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.white38,
                                          fontSize: 15,
                                          fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                            // Minute Column Selector
                            Expanded(
                              flex: 2,
                              child: ListWheelScrollView.useDelegate(
                                itemExtent: 40,
                                diameterRatio: 1.2,
                                physics: const FixedExtentScrollPhysics(),
                                controller: FixedExtentScrollController(initialItem: initialMinuteIndex),
                                onSelectedItemChanged: (index) {
                                  setBottomSheetState(() {
                                    localMinuteText = minuteOptions[index];
                                  });
                                },
                                childDelegate: ListWheelChildBuilderDelegate(
                                  childCount: minuteOptions.length,
                                  builder: (context, index) {
                                    final isSelected = localMinuteText == minuteOptions[index];
                                    return Center(
                                      child: Text(
                                        minuteOptions[index],
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.white38,
                                          fontSize: 15,
                                          fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Info message card with truck icon
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.06)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_shipping_rounded, color: Color(0xFF3B82F6), size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'The truck will arrive on ${localDateText.toLowerCase()}, by $localHourText:$localMinuteText',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Next Button
                  AppButton(
                    text: 'Next',
                    color: const Color(0xFFEF4444),
                    gradientColors: const [
                      Color(0xFFFF4E2B),
                      Color(0xFFEF4444),
                    ],
                    onPressed: () {
                      setState(() {
                        _selectedScheduleOption = 'scheduled';
                        _selectedDateText = localDateText;
                        _selectedHourText = localHourText;
                        _selectedMinuteText = localMinuteText;
                      });
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Troubleshooting Help Modal Dialog
  void _showTroubleshootingDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0E1428),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.help_outline_rounded, color: Color(0xFF3B82F6)),
              SizedBox(width: 10),
              Text(
                'Troubleshooting Guide',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHelpItem(
                  '1. Autocomplete yields no results?',
                  'Verify that the "Places API" is enabled in your Google Cloud Console for the configured API key and that billing is enabled on your account.',
                ),
                const SizedBox(height: 14),
                _buildHelpItem(
                  '2. Direct straight lines instead of road route?',
                  'Check if "Directions API" is enabled in your Google Console. If the Directions request fails or is blocked, the app automatically switches to its local street-grid routing simulation.',
                ),
                const SizedBox(height: 14),
                _buildHelpItem(
                  '3. Grey grid map?',
                  'Verify maps API credentials and restrictions. Ensure your package names or bundle identifiers are authorized inside GCP Credentials settings.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('GOT IT', style: TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHelpItem(String title, String desc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          desc,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12, height: 1.4),
        ),
      ],
    );
  }

  // Wizard navigation handlers
  void _nextStep() {
    if (_currentStep == 1) {
      if (_pickupLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a pickup location first.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      setState(() {
        _currentStep = 2;
        _autocompleteResults = [];
        _searchController.clear();
      });
      // Move camera to search default if dropoff not set yet
      if (_dropoffLocation != null) {
        _mapController?.animateCamera(CameraUpdate.newLatLng(_dropoffLocation!));
      }
    } else if (_currentStep == 2) {
      if (_dropoffLocation == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select a destination location first.'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }
      setState(() {
        _currentStep = 3;
      });
      _fetchRouteAndStats();
    }
  }

  void _prevStep() {
    if (_currentStep == 2) {
      setState(() {
        _currentStep = 1;
        _autocompleteResults = [];
        _searchController.clear();
      });
      if (_pickupLocation != null) {
        _mapController?.animateCamera(CameraUpdate.newLatLng(_pickupLocation!));
      }
    } else if (_currentStep == 3) {
      setState(() {
        _currentStep = 2;
        _polylines = {};
        _updateMarkers();
      });
      if (_dropoffLocation != null) {
        _mapController?.animateCamera(CameraUpdate.newLatLng(_dropoffLocation!));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1428),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep > 1) {
              _prevStep();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        title: Text(
          _currentStep == 1
              ? 'Pickup Location'
              : _currentStep == 2
                  ? 'Destination'
                  : 'Route Confirmation',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: 'Troubleshooting Help',
            onPressed: _showTroubleshootingDialog,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Google Map Widget
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: _defaultLocation,
              zoom: 12.0,
            ),
            onMapCreated: _onMapCreated,
            onTap: _handleMapTap,
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: _myLocationEnabled,
            myLocationButtonEnabled: false, // Custom FAB below
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
            compassEnabled: true,
          ),

          // Central Pin Icon (only during steps 1 & 2 to guide tapping)
          if (_currentStep < 3 && (_currentStep == 1 ? _pickupLocation == null : _dropoffLocation == null))
            IgnorePointer(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E1428).withOpacity(0.85),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                      ),
                      child: Text(
                        _currentStep == 1 ? '📍 Tap map to set PICKUP' : '📍 Tap map to set DESTINATION',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Icon(
                      Icons.add_location_alt_rounded,
                      color: _currentStep == 1 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                      size: 38,
                    ),
                  ],
                ),
              ),
            ),

          // Full Screen Glass Loading Overlay for APIs
          if (_isLoading)
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.5),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF3B82F6),
                    strokeWidth: 3,
                  ),
                ),
              ),
            ),

          // Top Header step tracker & Autocomplete Search Section
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Column(
              children: [


                // Search Panel (Only visible during placement steps 1 & 2)
                if (_currentStep < 3)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1428).withOpacity(0.92),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.2),
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12)],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _searchController,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: _currentStep == 1
                                ? 'Search pickup location...'
                                : 'Search destination location...',
                            hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13),
                            prefixIcon: Icon(
                              _currentStep == 1 ? Icons.my_location : Icons.location_on,
                              color: _currentStep == 1 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              size: 18,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close, color: Colors.white54, size: 16),
                                    onPressed: () {
                                      _searchController.clear();
                                      _searchAutocomplete('');
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor: const Color(0xFF181F38),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.white.withOpacity(0.04)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.2),
                            ),
                          ),
                          onChanged: _searchAutocomplete,
                        ),

                        // Selected address display
                        if (_searchController.text.isEmpty) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(
                                Icons.pin_drop,
                                size: 14,
                                color: _currentStep == 1 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _currentStep == 1
                                      ? (_pickupAddress.isEmpty ? 'Pickup: Not set yet (Tap map or search)' : _pickupAddress)
                                      : (_dropoffAddress.isEmpty ? 'Destination: Not set yet (Tap map or search)' : _dropoffAddress),
                                  style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ]
                      ],
                    ),
                  ),

                // Search Results Dropdown overlay
                if (_currentStep < 3 && _autocompleteResults.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    height: 200,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1428),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.2),
                      boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 12)],
                    ),
                    child: ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: _autocompleteResults.length,
                      itemBuilder: (context, idx) {
                        final pred = _autocompleteResults[idx];
                        final mainText = pred['structured_formatting']?['main_text'] ?? pred['description'];
                        final secText = pred['structured_formatting']?['secondary_text'] ?? '';
                        return Card(
                          color: const Color(0xFF181F38).withOpacity(0.6),
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            dense: true,
                            leading: const Icon(Icons.location_pin, color: Color(0xFF3B82F6), size: 18),
                            title: Text(
                              mainText as String,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                            subtitle: secText.isNotEmpty
                                ? Text(
                                    secText as String,
                                    style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10),
                                  )
                                : null,
                            onTap: () => _handleSelection(pred),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Action Panel
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Floating Action Button: Current Location (Only during steps 1 & 2)
                if (_currentStep < 3)
                  FloatingActionButton(
                    heroTag: 'locate_me_fab',
                    backgroundColor: const Color(0xFF0E1428),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.white.withOpacity(0.12), width: 1.5),
                    ),
                    onPressed: _zoomToCurrentLocation,
                    child: const Icon(Icons.my_location_rounded, color: Color(0xFF3B82F6)),
                  ),
                const SizedBox(height: 12),

                // Wizard Card controls
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1428).withOpacity(0.95),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.2),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 16, offset: Offset(0, 8))],
                  ),
                  child: Column(
                    children: [
                      if (_currentStep == 3) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'ROUTE DISTANCE',
                              style: TextStyle(color: Color(0xFF3B82F6), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                            ),
                            Text(
                              '${_distanceKm.toStringAsFixed(1)} KM (${_distanceMiles.toStringAsFixed(1)} Miles)',
                              style: const TextStyle(color: Color(0xFF34D399), fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(color: Colors.white10, height: 1),
                        const SizedBox(height: 14),

                        // Same day vs scheduled booking option selection
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedScheduleOption = 'instant';
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: _selectedScheduleOption == 'instant'
                                  ? const Color(0xFF2563EB).withOpacity(0.12)
                                  : const Color(0xFF181F38).withOpacity(0.5),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _selectedScheduleOption == 'instant'
                                    ? const Color(0xFF2563EB)
                                    : Colors.white.withOpacity(0.06),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Instant Move (Same Day)',
                                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Our truck will arrive at your pickup location shortly',
                                        style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10.5),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _selectedScheduleOption == 'instant' ? const Color(0xFFEF4444) : Colors.transparent,
                                    border: Border.all(
                                      color: _selectedScheduleOption == 'instant' ? const Color(0xFFEF4444) : Colors.white30,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _selectedScheduleOption == 'instant'
                                      ? const Icon(Icons.check, color: Colors.white, size: 12)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () {
                            _showDateTimePickerBottomSheet();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: _selectedScheduleOption == 'scheduled'
                                  ? const Color(0xFF2563EB).withOpacity(0.12)
                                  : const Color(0xFF181F38).withOpacity(0.5),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _selectedScheduleOption == 'scheduled'
                                    ? const Color(0xFF2563EB)
                                    : Colors.white.withOpacity(0.06),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _selectedScheduleOption == 'scheduled'
                                            ? 'Scheduled: $_selectedDateText, $_selectedHourText:$_selectedMinuteText'
                                            : 'Order for a specific time',
                                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _selectedScheduleOption == 'scheduled'
                                            ? 'Tap to reschedule date and time slot'
                                            : 'Schedule a delivery slot for tomorrow or later',
                                        style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10.5),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _selectedScheduleOption == 'scheduled' ? const Color(0xFFEF4444) : Colors.transparent,
                                    border: Border.all(
                                      color: _selectedScheduleOption == 'scheduled' ? const Color(0xFFEF4444) : Colors.white30,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: _selectedScheduleOption == 'scheduled'
                                      ? const Icon(Icons.check, color: Colors.white, size: 12)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ] else ...[
                        // Address display summary card (Steps 1 & 2)
                        Row(
                          children: [
                            Icon(
                              _currentStep == 1 ? Icons.info_outline : Icons.arrow_forward_outlined,
                              color: const Color(0xFF3B82F6),
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _currentStep == 1
                                    ? 'Confirm where your moving items will be loaded from.'
                                    : 'Select the destination address where items will be delivered.',
                                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Wizard button rows
                      AppButton(
                        text: _currentStep == 1
                            ? 'Confirm Pickup →'
                            : _currentStep == 2
                                ? 'Confirm Drop-off →'
                                : 'Proceed to Details →',
                        color: const Color(0xFF2563EB),
                        gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                        onPressed: _currentStep == 3
                            ? () {
                                Navigator.pushNamed(
                                  context,
                                  '/map-booking-details',
                                  arguments: {
                                    'pickupAddress': _pickupAddress,
                                    'pickupLatLng': _pickupLocation!,
                                    'dropoffAddress': _dropoffAddress,
                                    'dropoffLatLng': _dropoffLocation!,
                                    'distanceKm': _distanceKm,
                                    'durationMinutes': _durationMinutes,
                                    'bookingScheduleType': _selectedScheduleOption,
                                    'scheduledDateText': _selectedDateText,
                                    'scheduledHourText': _selectedHourText,
                                    'scheduledMinuteText': _selectedMinuteText,
                                  },
                                );
                              }
                            : _nextStep,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }




}
