import 'package:flutter/material.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';
import 'package:network_mover/features/auth/data/datasource/auth_local_datasource.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentBottomTab = 0;

  // Price Estimator States
  String _selectedTruckSize = 'Medium Truck';
  double _distanceKm = 15.0;

  // Active Booking State
  final bool _hasActiveBooking = true;

  final _localDataSource = AuthLocalDataSource();
  String _firstName = '';
  String _avatarLetter = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await _localDataSource.getUser();
    if (user != null && mounted) {
      setState(() {
        _firstName = user.firstName;
        _avatarLetter = user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : '';
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // Calculate real-time estimated price based on truck size and distance (UAE AED Pricing)
  double _calculateEstimate() {
    double basePrice = 220.0; // Medium Truck
    double perKmPrice = 9.0;

    if (_selectedTruckSize == 'Small Van') {
      basePrice = 150.0;
      perKmPrice = 9.0;
    } else if (_selectedTruckSize == 'Large Container') {
      basePrice = 340.0;
      perKmPrice = 9.0;
    }

    return basePrice + (perKmPrice * _distanceKm);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19), // Match the dark background image
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // 1. Digital Tech Connection background artwork
            Positioned.fill(
              child: Image.asset(
                'assets/images/dashboard_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Subtle royal-blue animated plexus nodes floating above the background artwork
            Positioned.fill(
              child: PlexusBackgroundWidget(
                color: const Color(0xFF2563EB).withOpacity(0.35),
              ),
            ),

            // 3. Smooth translucent obsidian mask so background remains visible but text is extremely readable
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.74),
              ),
            ),

            // Main scrollable workspace content
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // Header Section (Avatar, Name, Location, Notifications)
                      _buildHeader(),

                      const SizedBox(height: 20),

                      // Asymmetric Service Card Grid (Yango Style)
                      _buildYangoGrid(),

                      const SizedBox(height: 20),

                      // Unified "Where to?" Search & Promo Card
                      _buildWhereToSearchCard(),

                      const SizedBox(height: 20),

                      // Recent Destination Suggestions
                      const Text(
                        'RECENT DESTINATIONS',
                        style: TextStyle(
                          color: Color(0xFF3B82F6),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _buildRecentDestinations(),

                      const SizedBox(height: 24),

                      // Active Booking Section (Ongoing Move)
                      if (_hasActiveBooking) ...[
                        _buildActiveBookingWidget(),
                        const SizedBox(height: 24),
                      ],

                      // promotions (Visual Banners)
                      const Text(
                        'PROMOTIONS & SPECIAL OFFERS',
                        style: TextStyle(
                          color: Color(0xFF3B82F6),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _buildYangoPromotions(),

                      const SizedBox(height: 24),

                      // Price Estimation Widget
                      _buildPriceEstimatorWidget(),

                      const SizedBox(height: 24),

                      // Trust Indicators
                      _buildTrustIndicators(),

                      const SizedBox(height: 100), // Spacing for Bottom Nav
                    ],
                  ),
                ),
              ),
            ),

            // Floating Frosted Bottom Navigation Nav bar
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: _buildBottomNavWidget(),
            ),
          ],
        ),
      ),
    );
  }

  // Header Section
  Widget _buildHeader() {
    return Row(
      children: [
        // User Profile Pic
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/profile'),
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.8), width: 1.5),
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF1E293B),
              child: Text(
                _avatarLetter.isNotEmpty ? _avatarLetter : 'G',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // Greeting and Location
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${_getGreeting()}, ${_firstName.isNotEmpty ? _firstName : 'Guest'}',
                    style: const TextStyle(
                      color: Colors.white, // Crisp high-contrast white text
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('👋', style: TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: Color(0xFF3B82F6), size: 14),
                  const SizedBox(width: 4),
                  const Text(
                    'Dubai, UAE',
                    style: TextStyle(
                      color: Color(0xFF93C5FD), // Sky blue subtitle
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Notifications with red active alert dot
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF0E1428).withOpacity(0.8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.2),
              ),
              child: IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 22),
                onPressed: () => Navigator.pushNamed(context, '/notifications'),
              ),
            ),
            Positioned(
              right: 2,
              top: 2,
              child: Container(
                width: 8.5,
                height: 8.5,
                decoration: const BoxDecoration(
                  color: Colors.redAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Asymmetric Service Card Grid (Yango Style)
  Widget _buildYangoGrid() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Left Column (2 small cards)
            Expanded(
              flex: 1,
              child: Column(
                children: [
                  // Residential Move Card
                  _buildGridCard(
                    title: 'Residential',
                    subtitle: 'Home & apartment move',
                    icon: Icons.home_rounded,
                    color: const Color(0xFF10B981),
                    height: 82,
                    onTap: () => Navigator.pushNamed(context, '/map'),
                  ),
                  const SizedBox(height: 12),
                  // Commercial Move Card
                  _buildGridCard(
                    title: 'Commercial',
                    subtitle: 'Office & corporate shift',
                    icon: Icons.business_rounded,
                    color: const Color(0xFFF59E0B),
                    height: 82,
                    onTap: () => Navigator.pushNamed(context, '/map'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Right Side (1 large card)
            Expanded(
              flex: 1,
              child: _buildGridCard(
                title: 'Cargo & Cargo Taxi',
                subtitle: 'Deliver single items, furniture, or heavy loads instantly',
                icon: Icons.local_shipping_rounded,
                color: const Color(0xFF3B82F6),
                height: 176,
                isLarge: true,
                onTap: () => Navigator.pushNamed(context, '/map'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildGridCard(
                title: 'Storage Solutions',
                subtitle: 'Vaults & spaces',
                icon: Icons.warehouse_rounded,
                color: const Color(0xFF8B5CF6),
                height: 82,
                onTap: () => _showServiceDetails('Storage Solutions', 'Secure, climate-controlled storage vaults for short or long-term storage of furniture and boxes.'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildGridCard(
                title: 'International Cargo',
                subtitle: 'Global logistics',
                icon: Icons.public_rounded,
                color: const Color(0xFF0D9488),
                height: 82,
                onTap: () => _showServiceDetails('International Cargo', 'Cross-border logistics, customs clearance, and global freight forwarding for relocations.'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildGridCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required double height,
    required VoidCallback onTap,
    bool isLarge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1428).withOpacity(0.85),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              top: isLarge ? 10 : 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: isLarge ? 48 : 22,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    width: isLarge ? 110 : 130,
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.45),
                        fontSize: 10,
                        height: 1.2,
                      ),
                      maxLines: isLarge ? 3 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showServiceDetails(String title, String desc) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0E1428),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            title,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          content: Text(
            desc,
            style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, height: 1.4),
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

  Widget _buildWhereToSearchCard() {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/map'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF0E1428).withOpacity(0.92),
              const Color(0xFF151F3D).withOpacity(0.92),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: const Color(0xFF3B82F6).withOpacity(0.22),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
            BoxShadow(
              color: const Color(0xFF2563EB).withOpacity(0.05),
              blurRadius: 30,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Where to search trigger
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_shipping_rounded,
                    color: Color(0xFF60A5FA),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Where are you moving to?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Tap to select pickup & drop-off locations',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.45),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ],
            ),
            
            // Elegant Divider
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Divider(
                color: Colors.white.withOpacity(0.08),
                height: 1,
                thickness: 1,
              ),
            ),

            // Bottom Row: Starting Rate Promo Info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    color: Color(0xFF34D399),
                    size: 15,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: const TextStyle(fontSize: 13, color: Colors.white, fontFamily: 'Mulish'),
                          children: [
                            TextSpan(
                              text: 'Transit estimates start from ',
                              style: TextStyle(color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.bold),
                            ),
                            const TextSpan(
                              text: 'AED 150',
                              style: TextStyle(
                                color: Color(0xFF34D399),
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Request a move and schedule a free survey to finalize your quote.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 10.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Active Booking Section
  Widget _buildActiveBookingWidget() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B).withOpacity(0.65), // Beautiful green translucent glass
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF059669).withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('🚚', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(
                    'Movers are on the way'.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF34D399), // Emerald green highlight text
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'ETA: 12 MINS',
                  style: TextStyle(color: Color(0xFF34D399), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Booking ID: #NM-9824',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Mover: Alex Carter • Toyota Dyna Hino',
                            style: TextStyle(color: Color(0xFF93C5FD), fontSize: 12.5, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/chat'),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withOpacity(0.12),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3), width: 1),
                            ),
                            child: const Icon(Icons.chat_bubble_rounded, color: Color(0xFF34D399), size: 12),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Track Live button
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Simulating map live tracking...'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                icon: const Icon(Icons.navigation_rounded, color: Colors.white, size: 14),
                label: const Text('Track Live'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Price Estimation Widget
  Widget _buildPriceEstimatorWidget() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(0.85),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PRICE ESTIMATOR',
            style: TextStyle(
              color: Color(0xFF3B82F6),
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),

          // Select Truck Size
          const Text(
            'Select Truck Size',
            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF181F38),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedTruckSize,
                dropdownColor: const Color(0xFF0E1428),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                isExpanded: true,
                items: ['Small Van', 'Medium Truck', 'Large Container'].map((truck) {
                  return DropdownMenuItem<String>(
                    value: truck,
                    child: Text(truck),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedTruckSize = val;
                    });
                  }
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Distance Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Distance (km)',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w900),
              ),
              Text(
                '${_distanceKm.round()} km',
                style: const TextStyle(color: Color(0xFF3B82F6), fontSize: 13, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF3B82F6),
              inactiveTrackColor: Colors.white.withOpacity(0.1),
              thumbColor: const Color(0xFF3B82F6),
              overlayColor: const Color(0xFF3B82F6).withOpacity(0.12),
              trackHeight: 4,
            ),
            child: Slider(
              value: _distanceKm,
              min: 1,
              max: 100,
              onChanged: (val) {
                setState(() {
                  _distanceKm = val;
                });
              },
            ),
          ),

          const SizedBox(height: 16),

          // Real-time price calculation row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimated Price',
                style: TextStyle(color: Color(0xFF93C5FD), fontSize: 13, fontWeight: FontWeight.bold),
              ),
              Text(
                'AED ${_calculateEstimate().toInt()}',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900),
              ),
            ],
          ),

          const SizedBox(height: 18),

          AppButton(
            text: 'Get Instant Quote',
            color: const Color(0xFF2563EB),
            gradientColors: const [
              Color(0xFF2563EB),
              Color(0xFF1D4ED8),
            ],
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Calculated estimate for $_selectedTruckSize: AED ${_calculateEstimate().toInt()}'),
                  backgroundColor: const Color(0xFF2563EB),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Promotions / Offers (Yango Visual Banner grid)
  Widget _buildYangoPromotions() {
    return Row(
      children: [
        // Left Card (Tall banner)
        Expanded(
          child: Container(
            height: 180,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'NEED A TRUCK?',
                      style: TextStyle(color: Color(0xFF93C5FD), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Get 20% Off Your First Move Today',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900, height: 1.3),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Code: MOVE20',
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        // Right Cards Column
        Expanded(
          child: Column(
            children: [
              // Top Right Card
              Container(
                height: 83,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0D9488).withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'SPEEDY EXPRESS',
                            style: TextStyle(color: Color(0xFF99F6E4), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Instant Cargo delivery within 1 hour',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, height: 1.2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('⚡', style: TextStyle(fontSize: 24)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Bottom Right Card
              Container(
                height: 83,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF831843), Color(0xFFDB2777)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFDB2777).withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'STORAGE',
                            style: TextStyle(color: Color(0xFFFBCFE8), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Safe & secure self storage vaults',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, height: 1.2),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Text('🔒', style: TextStyle(fontSize: 24)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentDestinations() {
    final recents = [
      {
        'title': 'Clifton Block 5, Karachi',
        'subtitle': 'Near BBQ Tonight, Karachi District, Sindh',
        'time': '15 mins ago'
      },
      {
        'title': 'Gulshan-e-Iqbal Block 13-D',
        'subtitle': 'Near Waseem Bagh, Gulshan Tehsil, Karachi',
        'time': '35 mins ago'
      },
      {
        'title': 'DHA Phase 6 (Ittehad Commercial)',
        'subtitle': 'Khayaban-e-Ittehad, Karachi City, Sindh',
        'time': '2 hours ago'
      },
    ];

    return Column(
      children: recents.map((loc) {
        return Card(
          color: Colors.transparent,
          elevation: 0,
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1428).withOpacity(0.8),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.06)),
              ),
              child: const Icon(Icons.location_on_outlined, color: Colors.white60, size: 18),
            ),
            title: Text(
              loc['title']!,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
            ),
            subtitle: Text(
              loc['subtitle']!,
              style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              loc['time']!,
              style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 10.5),
            ),
            onTap: () {
              Navigator.pushNamed(
                context,
                '/map',
                arguments: {
                  'prefilledDropoff': loc['title']
                },
              );
            },
          ),
        );
      }).toList(),
    );
  }

  // Trust Indicators
  Widget _buildTrustIndicators() {
    final trustItems = [
      {'label': 'Verified Movers'},
      {'label': 'Insurance Protection'},
      {'label': 'Real-Time Tracking'},
      {'label': 'Secure Payments'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(0.82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.12), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: Text(
              'TRUST & CREDIBILITY',
              style: TextStyle(
                color: Color(0xFF3B82F6),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.8,
            ),
            itemCount: trustItems.length,
            itemBuilder: (context, index) {
              final item = trustItems[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF181F38),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF10B981), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['label'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }



  // Floating Frosted Bottom Navigation widget
  Widget _buildBottomNavWidget() {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1020).withOpacity(0.92),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_rounded, 'Home', 0),
          _buildNavItem(Icons.calendar_month_rounded, 'Schedule', 1),
          _buildNavItem(Icons.chat_bubble_outline_rounded, 'Chat', 2),
          _buildNavItem(Icons.person_outline_rounded, 'Profile', 3),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isActive = _currentBottomTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentBottomTab = index;
        });

        if (index == 2) {
          Navigator.pushNamed(context, '/chat');
        }
        if (index == 3) {
          Navigator.pushNamed(context, '/profile');
        }
      },
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? const Color(0xFF3B82F6) : Colors.white.withOpacity(0.4),
              size: 24,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: isActive ? const Color(0xFF3B82F6) : Colors.white.withOpacity(0.4),
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w900 : FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

