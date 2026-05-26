import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/core/services/lookup_service.dart';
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
  int _currentStep = 0;
  final int _totalSteps = 7;

  // API Lists
  List<LookupResponse> _categories = [];
  List<PropertyTypeResponse> _allTypes = [];
  List<PropertySizeResponse> _allSizes = [];
  List<LookupResponse> _occupancies = [];
  List<LookupResponse> _floors = [];
  List<LookupResponse> _buildingAccesses = [];
  List<LookupResponse> _parkingAccesses = [];
  List<LookupResponse> _restrictions = [];
  bool _isLoadingData = true;

  // --- WIZARD STATES ---

  // Pickup Property Details
  LookupResponse? _pickupCategory;
  List<PropertyTypeResponse> _pickupTypes = [];
  PropertyTypeResponse? _pickupType;
  List<PropertySizeResponse> _pickupSizes = [];
  PropertySizeResponse? _pickupSize;
  LookupResponse? _pickupOccupancy;

  // Pickup Access Details
  LookupResponse? _pickupFloor;
  LookupResponse? _pickupBuildingAccess;
  LookupResponse? _pickupParkingAccess;
  final List<LookupResponse> _pickupRestrictions = [];
  double _pickupDistance = 30.0; // Distance in meters from truck to entrance
  bool _pickupApprovalRequired = false;
  bool _pickupElevatorArranged = false;

  // Destination Property Details
  LookupResponse? _destCategory;
  List<PropertyTypeResponse> _destTypes = [];
  PropertyTypeResponse? _destType;
  List<PropertySizeResponse> _destSizes = [];
  PropertySizeResponse? _destSize;
  LookupResponse? _destOccupancy;

  // Destination Access Details
  LookupResponse? _destFloor;
  LookupResponse? _destBuildingAccess;
  LookupResponse? _destParkingAccess;
  final List<LookupResponse> _destRestrictions = [];
  double _destDistance = 30.0;
  bool _destApprovalRequired = false;
  bool _destElevatorArranged = false;

  // Slot Selection
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 3));
  String? _selectedTimeSlot = '10:30 AM';

  // Payment Selection
  String _selectedPaymentMethod = 'card';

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
        _lookupService.getPropertyTypes(),
        _lookupService.getPropertySizes(),
        _lookupService.getOccupancyTypes(),
        _lookupService.getFloorTypes(),
        _lookupService.getBuildingAccessTypes(),
        _lookupService.getParkingAccessTypes(),
        _lookupService.getAccessRestrictionTypes(),
      ]);

      setState(() {
        _categories = results[0] as List<LookupResponse>;
        _allTypes = results[1] as List<PropertyTypeResponse>;
        _allSizes = results[2] as List<PropertySizeResponse>;
        _occupancies = results[3] as List<LookupResponse>;
        _floors = results[4] as List<LookupResponse>;
        _buildingAccesses = results[5] as List<LookupResponse>;
        _parkingAccesses = results[6] as List<LookupResponse>;
        _restrictions = results[7] as List<LookupResponse>;
        _isLoadingData = false;

        // Set initial defaults
        if (_categories.isNotEmpty) {
          _pickupCategory = _categories[0];
          _destCategory = _categories[0];
          _filterPickupTypes(_pickupCategory!);
          _filterDestTypes(_destCategory!);
        }

        if (_occupancies.isNotEmpty) {
          _pickupOccupancy = _occupancies[0];
          _destOccupancy = _occupancies[0];
        }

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
    } catch (_) {
      setState(() {
        _isLoadingData = false;
      });
    }
  }

  // --- FILTER HELPERS ---

  void _filterPickupTypes(LookupResponse category) {
    _pickupTypes = _allTypes.where((t) => t.category.id == category.id).toList();
    if (_pickupTypes.isNotEmpty) {
      _pickupType = _pickupTypes[0];
      _filterPickupSizes(_pickupType!);
    } else {
      _pickupType = null;
      _pickupSizes = [];
      _pickupSize = null;
    }
  }

  void _filterPickupSizes(PropertyTypeResponse type) {
    _pickupSizes = _allSizes.where((s) => s.type.id == type.id).toList();
    if (_pickupSizes.isNotEmpty) {
      _pickupSize = _pickupSizes[0];
    } else {
      _pickupSize = null;
    }
  }

  void _filterDestTypes(LookupResponse category) {
    _destTypes = _allTypes.where((t) => t.category.id == category.id).toList();
    if (_destTypes.isNotEmpty) {
      _destType = _destTypes[0];
      _filterDestSizes(_destType!);
    } else {
      _destType = null;
      _destSizes = [];
      _destSize = null;
    }
  }

  void _filterDestSizes(PropertyTypeResponse type) {
    _destSizes = _allSizes.where((s) => s.type.id == type.id).toList();
    if (_destSizes.isNotEmpty) {
      _destSize = _destSizes[0];
    } else {
      _destSize = null;
    }
  }

  // --- PRICING ENGINE ---

  double get finalQuote {
    double basePrice = widget.bookingScheduleType == 'instant' ? 45.0 : 30.0;
    double total = basePrice + (2.5 * widget.distanceKm);

    // Property Size Surcharge
    double sizeCost = 80.0;
    if (_pickupSize != null) {
      final code = _pickupSize!.code;
      if (code.contains('STUDIO') || code.contains('SMALL')) {
        sizeCost = 50.0;
      } else if (code.contains('1BR') || code.contains('MED')) {
        sizeCost = 80.0;
      } else if (code.contains('2BR') || code.contains('LARGE')) {
        sizeCost = 140.0;
      } else if (code.contains('3BR')) {
        sizeCost = 200.0;
      } else if (code.contains('4BR')) {
        sizeCost = 280.0;
      } else if (code.contains('5BR') || code.contains('FULL')) {
        sizeCost = 400.0;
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
      total += pickupFloorLevel * 15.0;
    } else {
      total += pickupFloorLevel * 60.0; // Manual carry penalty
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
      total += destFloorLevel * 15.0;
    } else {
      total += destFloorLevel * 60.0; // Manual carry penalty
    }

    // Parking Access
    if (_pickupParkingAccess != null) {
      final code = _pickupParkingAccess!.code;
      if (code == 'BASEMENT' || code == 'LOAD_BAY') total += 20.0;
      else if (code == 'ROADSIDE') total += 30.0;
      else if (code == 'OUTDOOR') total += 15.0;
      else if (code == 'FAR_PARK') total += 50.0;
      else if (code == 'VERY_FAR_PARK') total += 100.0;
    }
    if (_destParkingAccess != null) {
      final code = _destParkingAccess!.code;
      if (code == 'BASEMENT' || code == 'LOAD_BAY') total += 20.0;
      else if (code == 'ROADSIDE') total += 30.0;
      else if (code == 'OUTDOOR') total += 15.0;
      else if (code == 'FAR_PARK') total += 50.0;
      else if (code == 'VERY_FAR_PARK') total += 100.0;
    }

    // Access Restrictions
    total += _pickupRestrictions.length * 20.0;
    total += _destRestrictions.length * 20.0;

    // Additional questions
    total += (_pickupDistance - 20).clamp(0, 200) * 0.5;
    total += (_destDistance - 20).clamp(0, 200) * 0.5;

    if (_pickupApprovalRequired) total += 25.0;
    if (_destApprovalRequired) total += 25.0;

    if (_pickupElevatorArranged) total -= 15.0;
    if (_destElevatorArranged) total -= 15.0;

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

  void _showContactRepresentativeDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF0E1428),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: const Color(0xFF2563EB).withOpacity(0.3), width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.support_agent_rounded,
                    color: Color(0xFF60A5FA),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Query Received!',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  'We have received your query. Our representative will contact you shortly.\n\nThank you for choosing us.',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                AppButton(
                  text: 'Return to Dashboard',
                  color: const Color(0xFF2563EB),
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

  void _showBookingConfirmedDialog() {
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
                  'MOVE CONFIRMED!',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your premium booking has been registered successfully.\n\nBooking ID: #NM-${1000 + DateTime.now().millisecond}\nDriver Assigned: Alex Carter',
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
                              _buildPickupPropertyStep(),
                              _buildPickupAccessStep(),
                              _buildDestPropertyStep(),
                              _buildDestAccessStep(),
                              _buildQuoteSummaryStep(),
                              _buildSlotSelectionStep(),
                              _buildPaymentStep(),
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
    String stepTitle = 'PICKUP DETAILS';
    if (_currentStep == 0) stepTitle = 'PICKUP PROPERTY';
    else if (_currentStep == 1) stepTitle = 'PICKUP ACCESS';
    else if (_currentStep == 2) stepTitle = 'DESTINATION PROPERTY';
    else if (_currentStep == 3) stepTitle = 'DESTINATION ACCESS';
    else if (_currentStep == 4) stepTitle = 'ESTIMATED QUOTE';
    else if (_currentStep == 5) stepTitle = 'BOOKING SCHEDULE';
    else if (_currentStep == 6) stepTitle = 'SECURE PAYMENT';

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

    if (_currentStep == 4) {
      // Summary Quote Step: split options
      return Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        decoration: BoxDecoration(color: bottomBg, border: borderDec),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _showContactRepresentativeDialog,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text(
                  'Contact Representative',
                  style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.w900, fontSize: 13),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AppButton(
                text: 'Book Now',
                color: const Color(0xFF2563EB),
                onPressed: _nextStep,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
      decoration: BoxDecoration(color: bottomBg, border: borderDec),
      child: AppButton(
        text: _currentStep == 6
            ? 'Process Payment of \$${finalQuote.toInt()}'
            : 'Continue Step',
        onPressed: () {
          if (_currentStep == 6) {
            _showBookingConfirmedDialog();
          } else {
            _nextStep();
          }
        },
      ),
    );
  }

  // --- STEP 1: PICKUP PROPERTY DETAILS ---
  Widget _buildPickupPropertyStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoAddressHeader('Pickup Address', widget.pickupAddress, const Color(0xFF10B981)),
          const SizedBox(height: 24),
          const Text('Property Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 16),

          // Category Dropdown
          _buildDropdownLabel('Property Category'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _pickupCategory,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _categories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _pickupCategory = val;
                    _filterPickupTypes(val);
                  });
                }
              },
            ),
          ),
          const SizedBox(height: 16),

          // Property Type Dropdown (Filtered)
          _buildDropdownLabel('Property Type'),
          _buildDropdownWrapper(
            child: DropdownButton<PropertyTypeResponse>(
              value: _pickupType,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _pickupTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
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
          const SizedBox(height: 16),

          // Property Size Dropdown (Filtered)
          _buildDropdownLabel('Property Size'),
          _buildDropdownWrapper(
            child: DropdownButton<PropertySizeResponse>(
              value: _pickupSize,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _pickupSizes.map((size) {
                return DropdownMenuItem(value: size, child: Text(size.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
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
          const SizedBox(height: 16),

          // Occupancy Type Dropdown
          _buildDropdownLabel('Occupancy Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _pickupOccupancy,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _occupancies.map((occ) {
                return DropdownMenuItem(value: occ, child: Text(occ.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _pickupOccupancy = val;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 2: PICKUP ACCESS DETAILS ---
  Widget _buildPickupAccessStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Access Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 16),

          // Floor Type
          _buildDropdownLabel('Floor Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _pickupFloor,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              items: _floors.map((flr) {
                return DropdownMenuItem(value: flr, child: Text(flr.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) => setState(() => _pickupFloor = val),
            ),
          ),
          const SizedBox(height: 16),

          // Building Access
          _buildDropdownLabel('Building Access Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _pickupBuildingAccess,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              items: _buildingAccesses.map((acc) {
                return DropdownMenuItem(value: acc, child: Text(acc.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) => setState(() => _pickupBuildingAccess = val),
            ),
          ),
          const SizedBox(height: 16),

          // Parking Access
          _buildDropdownLabel('Parking Access Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _pickupParkingAccess,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              items: _parkingAccesses.map((prk) {
                return DropdownMenuItem(value: prk, child: Text(prk.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) => setState(() => _pickupParkingAccess = val),
            ),
          ),
          const SizedBox(height: 24),

          // Access Restrictions (Multi-select)
          const Text('Access Restrictions (Multi-select)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
          const SizedBox(height: 10),
          _buildRestrictionsMultiSelect(_pickupRestrictions),
          const SizedBox(height: 24),

          // Additional Questions
          const Text('Additional Questions', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
          const SizedBox(height: 16),

          // Distance Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Walking distance from truck to entrance', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text('${_pickupDistance.round()} meters', style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          Slider(
            value: _pickupDistance,
            min: 10,
            max: 250,
            activeColor: const Color(0xFF3B82F6),
            onChanged: (val) => setState(() => _pickupDistance = val),
          ),
          const SizedBox(height: 10),

          // Switches
          _buildQuestionSwitch('Building management approval required?', _pickupApprovalRequired, (v) => setState(() => _pickupApprovalRequired = v)),
          const SizedBox(height: 8),
          _buildQuestionSwitch('Elevator booking already arranged?', _pickupElevatorArranged, (v) => setState(() => _pickupElevatorArranged = v)),
        ],
      ),
    );
  }

  // --- STEP 3: DESTINATION PROPERTY DETAILS ---
  Widget _buildDestPropertyStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoAddressHeader('Destination Address', widget.dropoffAddress, const Color(0xFFEF4444)),
          const SizedBox(height: 24),
          const Text('Property Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 16),

          // Category Dropdown
          _buildDropdownLabel('Property Category'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _destCategory,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _categories.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _destCategory = val;
                    _filterDestTypes(val);
                  });
                }
              },
            ),
          ),
          const SizedBox(height: 16),

          // Property Type Dropdown (Filtered)
          _buildDropdownLabel('Property Type'),
          _buildDropdownWrapper(
            child: DropdownButton<PropertyTypeResponse>(
              value: _destType,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _destTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _destType = val;
                    _filterDestSizes(val);
                  });
                }
              },
            ),
          ),
          const SizedBox(height: 16),

          // Property Size Dropdown (Filtered)
          _buildDropdownLabel('Property Size'),
          _buildDropdownWrapper(
            child: DropdownButton<PropertySizeResponse>(
              value: _destSize,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _destSizes.map((size) {
                return DropdownMenuItem(value: size, child: Text(size.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _destSize = val;
                  });
                }
              },
            ),
          ),
          const SizedBox(height: 16),

          // Occupancy Type Dropdown
          _buildDropdownLabel('Occupancy Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _destOccupancy,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
              items: _occupancies.map((occ) {
                return DropdownMenuItem(value: occ, child: Text(occ.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _destOccupancy = val;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 4: DESTINATION ACCESS DETAILS ---
  Widget _buildDestAccessStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Access Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 16),

          // Floor Type
          _buildDropdownLabel('Floor Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _destFloor,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              items: _floors.map((flr) {
                return DropdownMenuItem(value: flr, child: Text(flr.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) => setState(() => _destFloor = val),
            ),
          ),
          const SizedBox(height: 16),

          // Building Access
          _buildDropdownLabel('Building Access Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _destBuildingAccess,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              items: _buildingAccesses.map((acc) {
                return DropdownMenuItem(value: acc, child: Text(acc.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) => setState(() => _destBuildingAccess = val),
            ),
          ),
          const SizedBox(height: 16),

          // Parking Access
          _buildDropdownLabel('Parking Access Type'),
          _buildDropdownWrapper(
            child: DropdownButton<LookupResponse>(
              value: _destParkingAccess,
              dropdownColor: const Color(0xFF0E1428),
              isExpanded: true,
              underline: const SizedBox(),
              items: _parkingAccesses.map((prk) {
                return DropdownMenuItem(value: prk, child: Text(prk.name, style: const TextStyle(color: Colors.white, fontSize: 14)));
              }).toList(),
              onChanged: (val) => setState(() => _destParkingAccess = val),
            ),
          ),
          const SizedBox(height: 24),

          // Access Restrictions (Multi-select)
          const Text('Access Restrictions (Multi-select)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
          const SizedBox(height: 10),
          _buildRestrictionsMultiSelect(_destRestrictions),
          const SizedBox(height: 24),

          // Additional Questions
          const Text('Additional Questions', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
          const SizedBox(height: 16),

          // Distance Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Walking distance from truck to entrance', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text('${_destDistance.round()} meters', style: const TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
          Slider(
            value: _destDistance,
            min: 10,
            max: 250,
            activeColor: const Color(0xFF3B82F6),
            onChanged: (val) => setState(() => _destDistance = val),
          ),
          const SizedBox(height: 10),

          // Switches
          _buildQuestionSwitch('Building management approval required?', _destApprovalRequired, (v) => setState(() => _destApprovalRequired = v)),
          const SizedBox(height: 8),
          _buildQuestionSwitch('Elevator booking already arranged?', _destElevatorArranged, (v) => setState(() => _destElevatorArranged = v)),
        ],
      ),
    );
  }

  // --- STEP 5: QUOTE SUMMARY ---
  Widget _buildQuoteSummaryStep() {
    final hasPickupElevator = _pickupBuildingAccess != null && _pickupBuildingAccess!.code != 'NO_ELEVATOR';
    final hasDestElevator = _destBuildingAccess != null && _destBuildingAccess!.code != 'NO_ELEVATOR';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Move Calculation Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),

          // Route Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1428).withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
            ),
            child: Column(
              children: [
                _buildRouteSummaryRow('Pickup', widget.pickupAddress, const Color(0xFF10B981)),
                const Divider(height: 24, color: Colors.white10),
                _buildRouteSummaryRow('Drop-off', widget.dropoffAddress, const Color(0xFFEF4444)),
                const Divider(height: 24, color: Colors.white10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildRouteStat('Distance', '${widget.distanceKm.toStringAsFixed(1)} KM'),
                    _buildRouteStat('Est. Duration', '${widget.durationMinutes} Mins'),
                    _buildRouteStat('Size', _pickupSize?.name ?? 'Standard'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Itemized Charges
          const Text('Itemized Estimate Breakdown', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
          const SizedBox(height: 12),
          _buildPriceRow('Base Transit & Distance Fee', (widget.bookingScheduleType == 'instant' ? 45.0 : 30.0) + (2.5 * widget.distanceKm)),
          _buildPriceRow('Property Size Factor (${_pickupSize?.name ?? 'Studio'})', _pickupSize != null ? 80.0 : 50.0),
          _buildPriceRow('Floor Carry (Pickup: ${_pickupFloor?.name ?? 'GF'} • ${hasPickupElevator ? 'Elevator' : 'Stairs'})', hasPickupElevator ? 15.0 : 60.0),
          _buildPriceRow('Floor Carry (Dest: ${_destFloor?.name ?? 'GF'} • ${hasDestElevator ? 'Elevator' : 'Stairs'})', hasDestElevator ? 15.0 : 60.0),
          _buildPriceRow('Parking Access Difficulty Surcharge', 20.0),
          _buildPriceRow('Walking Carry / Distance Adjustments', (_pickupDistance + _destDistance) * 0.1),

          const Divider(height: 32, color: Colors.white12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL ESTIMATED VALUE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF93C5FD))),
              Text(
                '\$${finalQuote.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: Color(0xFF10B981)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- STEP 6: DATE & SLOT SELECTION ---
  Widget _buildSlotSelectionStep() {
    final List<String> slots = [
      if (widget.bookingScheduleType == 'instant') 'ASAP (Instant)',
      '08:00 AM',
      '10:30 AM',
      '01:00 PM',
      '03:30 PM',
      '06:00 PM',
    ];
    if (_selectedTimeSlot != null && !slots.contains(_selectedTimeSlot)) {
      slots.insert(0, _selectedTimeSlot!);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Move Time Window', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),

          // Date Selector
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1428).withOpacity(0.85),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, color: Color(0xFF60A5FA)),
                const SizedBox(width: 16),
                Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 90)),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: Color(0xFF2563EB),
                              onPrimary: Colors.white,
                              surface: Color(0xFF0E1428),
                              onSurface: Colors.white,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                    }
                  },
                  child: const Text('Change Date', style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text('Available Moving Slots', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
          const SizedBox(height: 14),

          // Slots
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: slots.map((slot) {
              final isSelected = _selectedTimeSlot == slot;
              return GestureDetector(
                onTap: () => setState(() => _selectedTimeSlot = slot),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF0E1428).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF2563EB) : Colors.white.withOpacity(0.08),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    slot,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white.withOpacity(0.7),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- STEP 7: SECURE PAYMENT ---
  Widget _buildPaymentStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Secure Checkout Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),

          // Digital Card
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF1E293B).withOpacity(0.9),
                  const Color(0xFF0F172A).withOpacity(0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.25), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('NETWORK MOVERS PREMIUM', style: TextStyle(color: Color(0xFF93C5FD), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('SECURE', style: TextStyle(color: Color(0xFF34D399), fontSize: 8, fontWeight: FontWeight.bold)),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Total Amount Authorized', style: TextStyle(color: Colors.white60, fontSize: 11)),
                Text(
                  '\$${finalQuote.toInt()}',
                  style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 20),
                const Text('•••• •••• •••• 9284', style: TextStyle(color: Colors.white70, fontSize: 15, letterSpacing: 2.5, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text('Select Billing Source', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
          const SizedBox(height: 14),

          // Options
          _buildPaymentOptionTile('Credit / Debit Platinum Card', Icons.credit_card_rounded, 'card'),
          const SizedBox(height: 10),
          _buildPaymentOptionTile('Secure Digital Wallet Transfer', Icons.wallet_rounded, 'wallet'),
          const SizedBox(height: 10),
          _buildPaymentOptionTile('Direct Bank Wire Transfer', Icons.account_balance_rounded, 'bank'),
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
        color: const Color(0xFF181F38),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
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
                Text(
                  res.name,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuestionSwitch(String question, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              question,
              style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF2563EB),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12.5)),
          Text(
            '\$${val.toInt()}',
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

  Widget _buildPaymentOptionTile(String title, IconData icon, String value) {
    final isSelected = _selectedPaymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = value),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E1428).withOpacity(0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.white.withOpacity(0.08), width: 1.2),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
          leading: Icon(icon, color: const Color(0xFF60A5FA), size: 20),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13)),
          trailing: Radio(
            value: value,
            groupValue: _selectedPaymentMethod,
            onChanged: (val) => setState(() => _selectedPaymentMethod = val as String),
            activeColor: const Color(0xFF2563EB),
          ),
        ),
      ),
    );
  }
}
