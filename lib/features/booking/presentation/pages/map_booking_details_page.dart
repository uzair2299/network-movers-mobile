import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/core/services/lookup_service.dart';
import 'package:network_mover/core/services/booking_service.dart';
import 'package:network_mover/features/booking/data/models/lookup_response.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';

class MapBookingDetailsPage extends StatefulWidget {
  final String pickupAddress;
  final LatLng pickupLatLng;
  final String dropoffAddress;
  final LatLng dropoffLatLng;
  final double distanceKm;
  final int durationMinutes;
  final String? bookingScheduleType;
  final String? scheduledDateText;
  final String? scheduledHourText;
  final String? scheduledMinuteText;

  const MapBookingDetailsPage({
    super.key,
    required this.pickupAddress,
    required this.pickupLatLng,
    required this.dropoffAddress,
    required this.dropoffLatLng,
    required this.distanceKm,
    required this.durationMinutes,
    this.bookingScheduleType,
    this.scheduledDateText,
    this.scheduledHourText,
    this.scheduledMinuteText,
  });

  @override
  State<MapBookingDetailsPage> createState() => _MapBookingDetailsPageState();
}

class _MapBookingDetailsPageState extends State<MapBookingDetailsPage> {
  final PageController _pageController = PageController();
  final LookupService _lookupService = LookupService();
  final BookingService _bookingService = BookingService();
  int _currentStep = 0;
  final int _totalSteps = 3;
  bool _isSubmitting = false;



  // API Lists
  List<LookupResponse> _categories = [];
  List<PropertyTypeResponse> _allTypes = [];
  List<PropertySizeResponse> _allSizes = [];
  List<LookupResponse> _floors = [];
  List<LookupResponse> _buildingAccesses = [];
  List<LookupResponse> _parkingAccesses = [];
  List<LookupResponse> _restrictions = [];
  bool _isLoadingData = true;
  bool _isLoadingTypes = false;
  String? _loadError;

  // --- WIZARD STATES ---

  // Pickup Property Details
  LookupResponse? _pickupCategory;
  List<PropertyTypeResponse> _pickupTypes = [];
  PropertyTypeResponse? _pickupType;
  List<PropertySizeResponse> _pickupSizes = [];
  PropertySizeResponse? _pickupSize;

  // Pickup Access Details
  LookupResponse? _pickupFloor;
  LookupResponse? _pickupBuildingAccess;
  LookupResponse? _pickupParkingAccess;
  final List<LookupResponse> _pickupRestrictions = [];




  // Destination Access Details
  LookupResponse? _destFloor;
  LookupResponse? _destBuildingAccess;
  LookupResponse? _destParkingAccess;
  final List<LookupResponse> _destRestrictions = [];


  // Slot Selection
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));
  String? _selectedTimeSlot = '10:30 AM';

  @override
  void initState() {
    super.initState();
    _initializeScheduling();
    _loadLookupData();
  }

  void _initializeScheduling() {
    if (widget.bookingScheduleType == 'instant') {
      _selectedDate = DateTime.now();
      _selectedTimeSlot = 'ASAP (Instant)';
    } else if (widget.scheduledDateText != null) {
      final dateText = widget.scheduledDateText!.toLowerCase();
      if (dateText.contains('today')) {
        _selectedDate = DateTime.now();
      } else if (dateText.contains('tomorrow')) {
        _selectedDate = DateTime.now().add(const Duration(days: 1));
      } else if (dateText.contains('2 days')) {
        _selectedDate = DateTime.now().add(const Duration(days: 2));
      } else if (dateText.contains('3 days')) {
        _selectedDate = DateTime.now().add(const Duration(days: 3));
      } else if (dateText.contains('4 days')) {
        _selectedDate = DateTime.now().add(const Duration(days: 4));
      } else if (dateText.contains('5 days')) {
        _selectedDate = DateTime.now().add(const Duration(days: 5));
      } else if (dateText.contains('6 days')) {
        _selectedDate = DateTime.now().add(const Duration(days: 6));
      } else {
        _selectedDate = DateTime.now().add(const Duration(days: 1));
      }

      if (widget.scheduledHourText != null && widget.scheduledMinuteText != null) {
        int hr = int.parse(widget.scheduledHourText!);
        String period = hr >= 12 ? 'PM' : 'AM';
        int displayHr = hr > 12 ? hr - 12 : (hr == 0 ? 12 : hr);
        String formattedHour = displayHr.toString().padLeft(2, '0');
        _selectedTimeSlot = '$formattedHour:${widget.scheduledMinuteText} $period';
      } else {
        _selectedTimeSlot = '10:30 AM';
      }
    }
  }

  Future<void> _loadLookupData() async {
    try {
      final results = await Future.wait([
        _lookupService.getPropertyCategories(),
        _lookupService.getPropertySizes(),
        _lookupService.getFloorTypes(),
        _lookupService.getBuildingAccessTypes(),
        _lookupService.getParkingAccessTypes(),
        _lookupService.getAccessRestrictionTypes(),
      ]);

      _categories = results[0] as List<LookupResponse>;
      _allSizes = results[1] as List<PropertySizeResponse>;
      _floors = results[2] as List<LookupResponse>;
      _buildingAccesses = results[3] as List<LookupResponse>;
      _parkingAccesses = results[4] as List<LookupResponse>;
      _restrictions = results[5] as List<LookupResponse>;

      if (_categories.isNotEmpty) {
        _pickupCategory = _categories[0];
        final types = await _lookupService.getPropertyTypesByCategory(_pickupCategory!.id);
        _pickupTypes = types;
        if (_pickupTypes.isNotEmpty) {
          _pickupType = _pickupTypes[0];
          _filterPickupSizes(_pickupType!);
        } else {
          _pickupType = null;
          _pickupSizes = [];
          _pickupSize = null;
        }
      }

      setState(() {
        _isLoadingData = false;

        if (_floors.isNotEmpty) {
          _pickupFloor = _floors[0];
          _destFloor = _floors[0];
        }

        if (_buildingAccesses.isNotEmpty) {
          _pickupBuildingAccess = _buildingAccesses[0];
          _destBuildingAccess = _buildingAccesses[0];
        }

        if (_parkingAccesses.isNotEmpty) {
          _pickupParkingAccess = _parkingAccesses[0];
          _destParkingAccess = _parkingAccesses[0];
        }
      });
    } catch (e) {
      print('DEBUG: _loadLookupData failed: $e');
      setState(() {
        _isLoadingData = false;
        _loadError = e.toString().contains('Unauthorized')
            ? 'Session expired. Please log out and log back in.'
            : 'Failed to load options. Check your connection and try again.';
      });
    }
  }

  // --- FILTER HELPERS ---

  Future<void> _filterPickupTypes(LookupResponse category) async {
    setState(() {
      _pickupCategory = category;
      _isLoadingTypes = true;
    });
    try {
      final types = await _lookupService.getPropertyTypesByCategory(category.id);
      setState(() {
        _pickupTypes = types;
        if (_pickupTypes.isNotEmpty) {
          _pickupType = _pickupTypes[0];
          _filterPickupSizes(_pickupType!);
        } else {
          _pickupType = null;
          _pickupSizes = [];
          _pickupSize = null;
        }
        _isLoadingTypes = false;
      });
    } catch (e) {
      print('DEBUG: _filterPickupTypes failed: $e');
      setState(() {
        _pickupTypes = [];
        _pickupType = null;
        _pickupSizes = [];
        _pickupSize = null;
        _isLoadingTypes = false;
      });
    }
  }

  void _filterPickupSizes(PropertyTypeResponse type) {
    _pickupSizes = _allSizes.where((s) => s.type.id == type.id).toList();
    if (_pickupSizes.isEmpty) {
      // Dynamic fallback based on Category of the property type
      final catCode = type.category.code;
      if (catCode == 'RES') {
        _pickupSizes = _allSizes.where((s) => s.type.code == 'APT').toList();
      } else if (catCode == 'COM' || catCode == 'IND') {
        _pickupSizes = _allSizes.where((s) => s.type.code == 'OFFICE').toList();
      }
    }
    
    if (_pickupSizes.isNotEmpty) {
      _pickupSize = _pickupSizes[0];
    } else {
      _pickupSize = null;
    }
  }



  // --- PRICING ENGINE ---

  double get finalQuote {
    // Standard AED pricing for UAE
    double basePrice = widget.bookingScheduleType == 'instant' ? 220.0 : 150.0;
    double total = basePrice + (9.0 * widget.distanceKm);

    // Property Size Surcharge (AED)
    double sizeCost = 290.0;
    if (_pickupSize != null) {
      final code = _pickupSize!.code;
      if (code.contains('STUDIO') || code.contains('SMALL')) {
        sizeCost = 180.0;
      } else if (code.contains('1BR') || code.contains('MED')) {
        sizeCost = 290.0;
      } else if (code.contains('2BR') || code.contains('LARGE')) {
        sizeCost = 510.0;
      } else if (code.contains('3BR')) {
        sizeCost = 730.0;
      } else if (code.contains('4BR')) {
        sizeCost = 1000.0;
      } else if (code.contains('5BR') || code.contains('FULL')) {
        sizeCost = 1450.0;
      }
    }
    total += sizeCost;

    // Category multiplier
    double multiplier = 1.0;
    if (_pickupCategory != null) {
      if (_pickupCategory!.code == 'COM') multiplier = 1.3;
      if (_pickupCategory!.code == 'IND') multiplier = 1.6;
      if (_pickupCategory!.code == 'STO') multiplier = 0.9;
    }
    total *= multiplier;

    // Pickup Floor and Elevator
    int pickupFloorLevel = 0;
    if (_pickupFloor != null) {
      final code = _pickupFloor!.code;
      if (code == 'MEZZANINE' || code == '1F') pickupFloorLevel = 1;
      else if (code == '2F') pickupFloorLevel = 2;
      else if (code == '3F') pickupFloorLevel = 3;
      else if (code == '4F_PLUS') pickupFloorLevel = 4;
      else if (code == 'PENTHOUSE') pickupFloorLevel = 5;
    }

    bool pickupHasElevator = _pickupBuildingAccess != null &&
        (_pickupBuildingAccess!.code == 'ELEVATOR' ||
            _pickupBuildingAccess!.code == 'SERVICE_ELEV' ||
            _pickupBuildingAccess!.code == 'FREIGHT_ELEV');

    if (pickupHasElevator) {
      total += pickupFloorLevel * 50.0;
    } else {
      total += pickupFloorLevel * 200.0; // Stairs manual carry surcharge (AED)
    }

    // Destination Floor and Elevator
    int destFloorLevel = 0;
    if (_destFloor != null) {
      final code = _destFloor!.code;
      if (code == 'MEZZANINE' || code == '1F') destFloorLevel = 1;
      else if (code == '2F') destFloorLevel = 2;
      else if (code == '3F') destFloorLevel = 3;
      else if (code == '4F_PLUS') destFloorLevel = 4;
      else if (code == 'PENTHOUSE') destFloorLevel = 5;
    }

    bool destHasElevator = _destBuildingAccess != null &&
        (_destBuildingAccess!.code == 'ELEVATOR' ||
            _destBuildingAccess!.code == 'SERVICE_ELEV' ||
            _destBuildingAccess!.code == 'FREIGHT_ELEV');

    if (destHasElevator) {
      total += destFloorLevel * 50.0;
    } else {
      total += destFloorLevel * 200.0; // Stairs manual carry surcharge (AED)
    }

    // Parking Access (AED)
    if (_pickupParkingAccess != null) {
      final code = _pickupParkingAccess!.code;
      if (code == 'BASEMENT' || code == 'LOAD_BAY') total += 70.0;
      else if (code == 'ROADSIDE') total += 110.0;
      else if (code == 'OUTDOOR') total += 50.0;
      else if (code == 'FAR_PARK') total += 180.0;
      else if (code == 'VERY_FAR_PARK') total += 360.0;
    }
    if (_destParkingAccess != null) {
      final code = _destParkingAccess!.code;
      if (code == 'BASEMENT' || code == 'LOAD_BAY') total += 70.0;
      else if (code == 'ROADSIDE') total += 110.0;
      else if (code == 'OUTDOOR') total += 50.0;
      else if (code == 'FAR_PARK') total += 180.0;
      else if (code == 'VERY_FAR_PARK') total += 360.0;
    }

    // Access Restrictions (AED)
    total += _pickupRestrictions.length * 70.0;
    total += _destRestrictions.length * 70.0;



    return total;
  }

  // --- NAVIGATION ---

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutQuart,
      );
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutQuart,
      );
    } else {
      Navigator.pop(context);
    }
  }


  void _showBookingConfirmedDialog(String bookingId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF0E1428),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: const Color(0xFF10B981).withOpacity(0.3), width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF10B981),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'REQUEST REGISTERED!',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your premium move request has been submitted successfully.\n\nRequest ID: $bookingId\n\nOur representative will contact you shortly to schedule a free physical or video survey and finalize your quote.',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Return to Dashboard',
                  color: const Color(0xFF10B981),
                  gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
                  onPressed: () {
                    Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDateTimeWithOffset(DateTime dt) {
    final offset = dt.timeZoneOffset;
    final hours = offset.inHours.abs().toString().padLeft(2, '0');
    final minutes = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final sign = offset.isNegative ? '-' : '+';
    return '${dt.toIso8601String()}$sign$hours:$minutes';
  }

  String _mapTimeToSlot(int hour) {
    if (hour >= 6 && hour < 9) return "EARLY_MORNING_6AM_9AM";
    if (hour >= 9 && hour < 12) return "MORNING_9AM_12PM";
    if (hour >= 12 && hour < 15) return "AFTERNOON_12PM_3PM";
    if (hour >= 15 && hour < 18) return "AFTERNOON_3PM_6PM";
    if (hour >= 18 && hour < 21) return "EVENING_6PM_9PM";
    return "NIGHT_9PM_12AM";
  }

  Future<void> _submitBooking() async {
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
    });

    final pFirst = widget.pickupAddress.split(',').first;
    final dFirst = widget.dropoffAddress.split(',').first;

    final String generatedName = "${_pickupType?.name ?? 'Apartment'} Move from $pFirst to $dFirst";
    final String generatedDesc = "Relocation of standard household items from ${widget.pickupAddress} to ${widget.dropoffAddress}";

    final isInstant = widget.bookingScheduleType == "instant";
    final scheduleType = isInstant ? "instant" : "scheduled";
    
    final scheduledDateStr = isInstant
        ? DateTime.now().toUtc().toIso8601String()
        : _formatDateTimeWithOffset(_selectedDate);

    final timeSlotStr = isInstant 
        ? "ASAP" 
        : (_selectedTimeSlot ?? "10:30 AM");

    final payload = {
      "name": generatedName,
      "description": generatedDesc,
      "route_details": {
        "pickup_address": widget.pickupAddress,
        "pickup_latitude": widget.pickupLatLng.latitude,
        "pickup_longitude": widget.pickupLatLng.longitude,
        "destination_address": widget.dropoffAddress,
        "destination_latitude": widget.dropoffLatLng.latitude,
        "destination_longitude": widget.dropoffLatLng.longitude,
        "distance_km": widget.distanceKm,
        "duration_minutes": widget.durationMinutes,
      },
      "scheduling": {
        "schedule_type": scheduleType,
        "scheduled_date": scheduledDateStr,
        "time_slot": timeSlotStr,
      },
      "move_specifications": {
        "property_category_id": _pickupCategory?.id,
        "property_type_id": _pickupType?.id,
        "property_size_id": _pickupSize?.id,
      },
      "access_details": {
        "pickup": {
          "floor_type_id": _pickupFloor?.id,
          "building_access_id": _pickupBuildingAccess?.id,
          "parking_access_id": _pickupParkingAccess?.id,
          "restriction_ids": _pickupRestrictions.map((r) => r.id).toList(),
        },
        "destination": {
          "floor_type_id": _destFloor?.id,
          "building_access_id": _destBuildingAccess?.id,
          "parking_access_id": _destParkingAccess?.id,
          "restriction_ids": _destRestrictions.map((r) => r.id).toList(),
        }
      }
    };

    try {
      final response = await _bookingService.createBooking(payload);
      final dynamic serverId = response?['id'] ?? response?['bookingNumber'] ?? response?['requestNumber'] ?? response?['booking_id'];
      final String displayId = serverId != null ? "#$serverId" : "#NM-${1000 + DateTime.now().millisecond}";

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        _showBookingConfirmedDialog(displayId);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit booking: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // Background artwork
            Positioned.fill(
              child: Image.asset(
                'assets/images/dashboard_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: PlexusBackgroundWidget(
                color: const Color(0xFF2563EB).withOpacity(0.35),
              ),
            ),
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.86),
              ),
            ),

            // Wizard content
            SafeArea(
              child: _isLoadingData
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF3B82F6),
                      ),
                    )
                  : _loadError != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.cloud_off_rounded,
                                    color: Color(0xFFEF4444), size: 56),
                                const SizedBox(height: 16),
                                Text(
                                  _loadError!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 15,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _isLoadingData = true;
                                      _loadError = null;
                                    });
                                    _loadLookupData();
                                  },
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Retry'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3B82F6),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            _buildHeaderAppBar(),
                            _buildProgressBar(),
                            Expanded(
                              child: PageView(
                                controller: _pageController,
                                physics: const NeverScrollableScrollPhysics(),
                                onPageChanged: (i) => setState(() => _currentStep = i),
                                children: [
                                  _buildMoveSpecsStep(),
                                  _buildUaeAccessPermitsStep(),
                                  _buildCheckoutStep(),
                                ],
                              ),
                            ),
                            _buildBottomActionButtons(),
                          ],
                        ),
            ),

          ],
        ),
      ),
    );
  }

  // --- HEADER APP BAR ---
  Widget _buildHeaderAppBar() {
    String stepTitle = 'MOVE DETAILS';
    if (_currentStep == 0) stepTitle = 'MOVE SPECIFICATIONS';
    else if (_currentStep == 1) stepTitle = 'UAE ACCESS & PERMITS';
    else if (_currentStep == 2) stepTitle = 'ESTIMATE & SURVEY REQUEST';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: _prevStep,
          ),
          Text(
            stepTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(width: 48), // Spacer
        ],
      ),
    );
  }

  // --- PROGRESS BAR ---
  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF2563EB) : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }),
      ),
    );
  }

  // --- BOTTOM ACTIONS BAR ---
  Widget _buildBottomActionButtons() {
    final bottomBg = const Color(0xFF0E1428).withOpacity(0.96);
    final borderDec = Border(top: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2));

    if (_currentStep == 2) {
      return Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        decoration: BoxDecoration(color: bottomBg, border: borderDec),
        child: AppButton(
          text: 'Submit Move Request →',
          isLoading: _isSubmitting,
          color: const Color(0xFF10B981),
          gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
          onPressed: () => _submitBooking(),
        ),
      );
    }

    String buttonText = 'Continue';
    if (_currentStep == 0) {
      buttonText = 'Configure Access & Permits →';
    } else if (_currentStep == 1) {
      buttonText = 'Generate Quote Estimate →';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
      decoration: BoxDecoration(color: bottomBg, border: borderDec),
      child: AppButton(
        text: buttonText,
        onPressed: _nextStep,
      ),
    );
  }

  // --- STEP 1: MOVE SPECIFICATIONS ---
  Widget _buildMoveSpecsStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoAddressHeader('Pickup Address', widget.pickupAddress, const Color(0xFF10B981)),
          const SizedBox(height: 12),
          _buildInfoAddressHeader('Destination Address', widget.dropoffAddress, const Color(0xFFEF4444)),
          const SizedBox(height: 24),
          
          // Unified Card: Property & Move Size Specifications
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1E295A).withOpacity(0.35), // Modern deep indigo glass
                  const Color(0xFF0F172A).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF3B82F6).withOpacity(0.2), // Sleek glowing border
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(0.04),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.home_work_rounded,
                        color: Color(0xFF60A5FA),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Property & Size details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDropdownLabel('Category'),
                          _buildDropdownWrapper(
                            child: DropdownButton<LookupResponse>(
                              value: _pickupCategory,
                              dropdownColor: const Color(0xFF0E1428),
                              isExpanded: true,
                              underline: const SizedBox(),
                              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                              items: _categories.map((cat) {
                                return DropdownMenuItem(value: cat, child: Text(cat.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  _filterPickupTypes(val);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDropdownLabel('Property Type'),
                          _buildDropdownWrapper(
                            child: _isLoadingTypes
                                ? const SizedBox(
                                    height: 48,
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xFF3B82F6),
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          'Loading...',
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : DropdownButton<PropertyTypeResponse>(
                                    value: _pickupType,
                                    dropdownColor: const Color(0xFF0E1428),
                                    isExpanded: true,
                                    underline: const SizedBox(),
                                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                                    items: _pickupTypes.map((type) {
                                      return DropdownMenuItem(value: type, child: Text(type.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          _pickupType = val;
                                          _filterPickupSizes(val);
                                        });
                                      }
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _buildDropdownLabel('Estimated Move Size'),
                _buildDropdownWrapper(
                  child: DropdownButton<PropertySizeResponse>(
                    value: _pickupSize,
                    dropdownColor: const Color(0xFF0E1428),
                    isExpanded: true,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                    items: _pickupSizes.map((size) {
                      return DropdownMenuItem(
                        value: size,
                        child: Text(
                          size.name,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _pickupSize = val;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // --- STEP 2: UAE ACCESS & PERMITS ---
  Widget _buildUaeAccessPermitsStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card for Pickup Building Access
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF10B981).withOpacity(0.08), // Subtle green glass glow
                  const Color(0xFF0F172A).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF10B981).withOpacity(0.25), // Green accent border
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF10B981).withOpacity(0.02),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.login_rounded,
                        color: Color(0xFF10B981),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Pickup Access & NOC',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDropdownLabel('Floor Type'),
                          _buildDropdownWrapper(
                            child: DropdownButton<LookupResponse>(
                              value: _pickupFloor,
                              dropdownColor: const Color(0xFF0E1428),
                              isExpanded: true,
                              underline: const SizedBox(),
                              items: _floors.map((flr) {
                                return DropdownMenuItem(value: flr, child: Text(flr.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                              }).toList(),
                              onChanged: (val) => setState(() => _pickupFloor = val),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDropdownLabel('Building Access'),
                          _buildDropdownWrapper(
                            child: DropdownButton<LookupResponse>(
                              value: _pickupBuildingAccess,
                              dropdownColor: const Color(0xFF0E1428),
                              isExpanded: true,
                              underline: const SizedBox(),
                              items: _buildingAccesses.map((acc) {
                                return DropdownMenuItem(value: acc, child: Text(acc.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                              }).toList(),
                              onChanged: (val) => setState(() => _pickupBuildingAccess = val),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDropdownLabel('Parking Access Type'),
                _buildDropdownWrapper(
                  child: DropdownButton<LookupResponse>(
                    value: _pickupParkingAccess,
                    dropdownColor: const Color(0xFF0E1428),
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: _parkingAccesses.map((prk) {
                      return DropdownMenuItem(value: prk, child: Text(prk.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                    }).toList(),
                    onChanged: (val) => setState(() => _pickupParkingAccess = val),
                  ),
                ),

                const SizedBox(height: 20),
                const Text('Access Restrictions', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 12)),
                const SizedBox(height: 10),
                _buildRestrictionsMultiSelect(_pickupRestrictions),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Card for Destination Building Access
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFFEF4444).withOpacity(0.08), // Subtle red glass glow
                  const Color(0xFF0F172A).withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFEF4444).withOpacity(0.25), // Red accent border
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFEF4444).withOpacity(0.02),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFEF4444),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Destination Access & NOC',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDropdownLabel('Floor Type'),
                          _buildDropdownWrapper(
                            child: DropdownButton<LookupResponse>(
                              value: _destFloor,
                              dropdownColor: const Color(0xFF0E1428),
                              isExpanded: true,
                              underline: const SizedBox(),
                              items: _floors.map((flr) {
                                return DropdownMenuItem(value: flr, child: Text(flr.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                              }).toList(),
                              onChanged: (val) => setState(() => _destFloor = val),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildDropdownLabel('Building Access'),
                          _buildDropdownWrapper(
                            child: DropdownButton<LookupResponse>(
                              value: _destBuildingAccess,
                              dropdownColor: const Color(0xFF0E1428),
                              isExpanded: true,
                              underline: const SizedBox(),
                              items: _buildingAccesses.map((acc) {
                                return DropdownMenuItem(value: acc, child: Text(acc.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                              }).toList(),
                              onChanged: (val) => setState(() => _destBuildingAccess = val),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDropdownLabel('Parking Access Type'),
                _buildDropdownWrapper(
                  child: DropdownButton<LookupResponse>(
                    value: _destParkingAccess,
                    dropdownColor: const Color(0xFF0E1428),
                    isExpanded: true,
                    underline: const SizedBox(),
                    items: _parkingAccesses.map((prk) {
                      return DropdownMenuItem(value: prk, child: Text(prk.name, style: const TextStyle(color: Colors.white, fontSize: 13)));
                    }).toList(),
                    onChanged: (val) => setState(() => _destParkingAccess = val),
                  ),
                ),

                const SizedBox(height: 20),
                const Text('Access Restrictions', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 12)),
                const SizedBox(height: 10),
                _buildRestrictionsMultiSelect(_destRestrictions),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 3: QUOTE, SCHEDULE & CHECKOUT ---
  Widget _buildCheckoutStep() {
    final hasPickupElevator = _pickupBuildingAccess != null && _pickupBuildingAccess!.code != 'NO_ELEVATOR';
    final hasDestElevator = _destBuildingAccess != null && _destBuildingAccess!.code != 'NO_ELEVATOR';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section 1: Route Summary
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1428).withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
            ),
            child: Column(
              children: [
                _buildRouteSummaryRow('Pickup', widget.pickupAddress, const Color(0xFF10B981)),
                const Divider(height: 20, color: Colors.white10),
                _buildRouteSummaryRow('Drop-off', widget.dropoffAddress, const Color(0xFFEF4444)),
                const Divider(height: 20, color: Colors.white10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildRouteStat('Distance', '${widget.distanceKm.toStringAsFixed(1)} KM'),
                    _buildRouteStat('Duration', '${widget.durationMinutes} Mins'),
                    _buildRouteStat('Size', _pickupSize?.name ?? 'Standard'),
                  ],
                ),
              ],
            ),
          ),

          // Section 3: Pricing Summary
          const Text('Quote Breakdown', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1428).withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPriceRow('Base Transit & Distance Fee', (widget.bookingScheduleType == 'instant' ? 220.0 : 150.0) + (9.0 * widget.distanceKm)),
                _buildPriceRow('Move Size Surcharge (${_pickupSize?.name ?? 'Standard'})', _pickupSize != null ? (_pickupSize!.code.contains('STUDIO') ? 180.0 : _pickupSize!.code.contains('1BR') ? 290.0 : _pickupSize!.code.contains('2BR') ? 510.0 : 730.0) : 290.0),
                _buildPriceRow('Pickup Floor Surcharge (${_pickupFloor?.name ?? 'GF'})', hasPickupElevator ? (_pickupFloor != null && _pickupFloor!.code != 'GF' ? 50.0 : 0.0) : (_pickupFloor != null && _pickupFloor!.code != 'GF' ? 200.0 : 0.0)),
                _buildPriceRow('Destination Floor Surcharge (${_destFloor?.name ?? 'GF'})', hasDestElevator ? (_destFloor != null && _destFloor!.code != 'GF' ? 50.0 : 0.0) : (_destFloor != null && _destFloor!.code != 'GF' ? 200.0 : 0.0)),
                


                const Divider(height: 24, color: Colors.white12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('TOTAL ESTIMATE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF93C5FD))),
                    Text(
                      'AED ${finalQuote.toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: Color(0xFF10B981)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline_rounded, color: Colors.white60, size: 14),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This is an initial estimate. The final binding quote will be provided after a quick video/physical survey or discussion with our representative.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 11,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // --- REUSABLE UI BUILDERS ---

  Widget _buildInfoAddressHeader(String label, String address, Color indicatorColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 36,
            decoration: BoxDecoration(
              color: indicatorColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(
                  address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        label,
        style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
      ),
    );
  }

  Widget _buildDropdownWrapper({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF141A30),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF3B82F6).withOpacity(0.12),
          width: 1.2,
        ),
      ),
      child: child,
    );
  }

  Widget _buildRestrictionsMultiSelect(List<LookupResponse> selectedList) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _restrictions.map((res) {
        final isSelected = selectedList.contains(res);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedList.remove(res);
              } else {
                selectedList.add(res);
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width - 80,
            ),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF2563EB).withOpacity(0.2) : const Color(0xFF0E1428).withOpacity(0.85),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFF2563EB) : Colors.white.withOpacity(0.08),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected ? Icons.check_box_outlined : Icons.check_box_outline_blank_rounded,
                  color: isSelected ? const Color(0xFF60A5FA) : Colors.white54,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    res.name,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }



  Widget _buildPriceRow(String label, double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12.5),
            ),
          ),
          const SizedBox(width: 16),
          Text(
            'AED ${val.toInt()}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSummaryRow(String label, String address, Color dotColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(address, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRouteStat(String label, String val) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9)),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
