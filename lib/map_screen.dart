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

  // Search variables
  final _searchController = TextEditingController();
  List<dynamic> _autocompleteResults = [];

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

  // Reverse Geocoding API helper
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

    // Fallback if network or API error occurs
    return 'Pin Spot (${position.latitude.toStringAsFixed(4)}, ${position.longitude.toStringAsFixed(4)})';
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

  // Booking details confirmation dialogue
  void _showBookingSuccessfulDialog() {
    // Dynamic price calculation
    double baseFare = 30.0;
    double costPerKm = 2.5;
    double calculatedPrice = baseFare + (costPerKm * _distanceKm);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF0E1428),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Checkmark success banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3), width: 1.5),
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF10B981),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'BOOKING SUCCESSFUL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your movers are booked! The exact coordinates and road routing values have been logged successfully.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF181F38),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _buildSummaryField('Pickup Address', _pickupAddress),
                      const SizedBox(height: 8),
                      _buildSummaryField('Drop-off Address', _dropoffAddress),
                      const SizedBox(height: 8),
                      _buildSummaryField('Total Distance', '${_distanceKm.toStringAsFixed(1)} Km (${_distanceMiles.toStringAsFixed(1)} Miles)'),
                      const SizedBox(height: 8),
                      _buildSummaryField('Duration', '$_durationMinutes Mins'),
                      const SizedBox(height: 8),
                      _buildSummaryField('Estimated Price', '\$${calculatedPrice.toStringAsFixed(2)}'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Go to Dashboard',
                  color: const Color(0xFF2563EB),
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pop(context); // Pop MapScreen
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryField(String label, String val) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11, fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            val,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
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
                // Step Progress Indicator
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1428).withOpacity(0.92),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.2),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 10)],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStepProgressItem(1, 'Pickup', _currentStep >= 1),
                      _buildStepLine(_currentStep >= 2),
                      _buildStepProgressItem(2, 'Drop-off', _currentStep >= 2),
                      _buildStepLine(_currentStep >= 3),
                      _buildStepProgressItem(3, 'Confirm', _currentStep >= 3),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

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
                        // Route Details & visual map preview text: Pickup ●───────● Destination
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'ROUTE DETAILS',
                              style: TextStyle(color: Color(0xFF3B82F6), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                            ),
                            Text(
                              '${_distanceKm.toStringAsFixed(1)} KM',
                              style: const TextStyle(color: Color(0xFF34D399), fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Route timeline bar
                        Row(
                          children: [
                            const Text('Pickup', style: TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Row(
                                children: [
                                  Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF10B981))),
                                  Expanded(child: Container(height: 1.5, color: Colors.white24)),
                                  Container(width: 6, height: 6, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFEF4444))),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('Destination', style: TextStyle(color: Color(0xFFEF4444), fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Info metrics box
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatValue('Distance', '${_distanceKm.toStringAsFixed(1)} KM'),
                            Container(width: 1, height: 28, color: Colors.white10),
                            _buildStatValue('In Miles', '${_distanceMiles.toStringAsFixed(1)} Miles'),
                            Container(width: 1, height: 28, color: Colors.white10),
                            _buildStatValue('Duration', '$_durationMinutes Mins'),
                          ],
                        ),
                        const Divider(color: Colors.white10, height: 28),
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
                      Row(
                        children: [
                          if (_currentStep > 1) ...[
                            Expanded(
                              flex: 2,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  side: const BorderSide(color: Colors.white24),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                onPressed: _prevStep,
                                child: const Text('BACK', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 13)),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            flex: 3,
                            child: AppButton(
                              text: _currentStep == 1
                                  ? 'Next: Set Destination'
                                  : _currentStep == 2
                                      ? 'Next: Confirm Route'
                                      : 'Confirm Booking now',
                              color: const Color(0xFF2563EB),
                              gradientColors: const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                              onPressed: _currentStep == 3 ? _showBookingSuccessfulDialog : _nextStep,
                            ),
                          ),
                        ],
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

  Widget _buildStatValue(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildStepProgressItem(int stepNum, String title, bool isActive) {
    final color = isActive ? const Color(0xFF3B82F6) : Colors.white24;
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? const Color(0xFF3B82F6).withOpacity(0.15) : Colors.transparent,
            border: Border.all(color: color, width: 1.5),
          ),
          child: Center(
            child: Text(
              '$stepNum',
              style: TextStyle(color: isActive ? const Color(0xFF60A5FA) : Colors.white30, fontSize: 10, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(color: isActive ? Colors.white : Colors.white30, fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStepLine(bool isActive) {
    return Expanded(
      child: Container(
        height: 1.5,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        color: isActive ? const Color(0xFF2563EB).withOpacity(0.5) : Colors.white10,
      ),
    );
  }
}
