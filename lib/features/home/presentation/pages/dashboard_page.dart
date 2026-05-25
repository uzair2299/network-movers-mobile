import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _currentBottomTab = 0;

  // Main Booking Card States
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  String _selectedMoveSize = 'Studio';
  final List<String> _moveSizes = ['Studio', '1 Bedroom', 'Office', 'Full House'];

  // Price Estimator States
  String _selectedTruckSize = 'Medium Truck';
  double _distanceKm = 15.0;

  // Active Booking State
  final bool _hasActiveBooking = true;

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  // Calculate real-time estimated price based on truck size and distance
  double _calculateEstimate() {
    double basePrice = 45.0;
    double perKmPrice = 2.5;

    if (_selectedTruckSize == 'Small Van') {
      basePrice = 25.0;
      perKmPrice = 1.5;
    } else if (_selectedTruckSize == 'Large Container') {
      basePrice = 95.0;
      perKmPrice = 4.0;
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

                      const SizedBox(height: 24),

                      // Main Booking Card (Most Important Focus)
                      _buildMainBookingCard(),

                      const SizedBox(height: 28),

                      // Active Booking Section (Ongoing Move)
                      if (_hasActiveBooking) ...[
                        _buildActiveBookingWidget(),
                        const SizedBox(height: 28),
                      ],

                      // Quick Service Categories
                      _buildServiceCategories(),

                      const SizedBox(height: 28),

                      // Price Estimation Widget
                      _buildPriceEstimatorWidget(),

                      const SizedBox(height: 28),

                      // Promotions / Offers
                      _buildPromotionsSection(),

                      const SizedBox(height: 28),

                      // Trust Indicators
                      _buildTrustIndicators(),

                      const SizedBox(height: 28),

                      // Recent Activity
                      _buildRecentActivity(),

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
            child: const CircleAvatar(
              radius: 24,
              backgroundColor: Color(0xFF1E293B),
              child: Text(
                'U',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
                    '${_getGreeting()}, Uzair',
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
                    'Karachi, Pakistan',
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

  // Main Booking Card
  Widget _buildMainBookingCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(0.85), // Frosted obsidian card background
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.12), // Fine glowing glass border
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.08), // Soft tech glow
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Prompt Header
          const Text(
            'WHERE ARE YOU MOVING TODAY?',
            style: TextStyle(
              color: Color(0xFF3B82F6), // Vibrant high-contrast blue label
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 18),

          // Pickup Field (solid background for absolute text readability)
          _buildCardInputField(
            controller: _pickupController,
            hint: 'Pickup Location',
            icon: Icons.my_location_rounded,
          ),

          const SizedBox(height: 14),

          // Dropoff Field
          _buildCardInputField(
            controller: _dropoffController,
            hint: 'Drop-off Location',
            icon: Icons.location_on_outlined,
          ),

          const SizedBox(height: 16),

          // Move Size Dropdown
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: Color(0xFF93C5FD), size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF181F38), // Opaque field background
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedMoveSize,
                      dropdownColor: const Color(0xFF0E1428),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                      items: _moveSizes.map((size) {
                        return DropdownMenuItem<String>(
                          value: size,
                          child: Text(size),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _selectedMoveSize = val;
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Primary Book Action
          AppButton(
            text: 'Book a Move',
            color: const Color(0xFF2563EB),
            gradientColors: const [
              Color(0xFF2563EB),
              Color(0xFF1D4ED8),
            ],
            onPressed: () {
              if (_pickupController.text.isEmpty || _dropoffController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter pickup and drop-off locations to proceed.'),
                    backgroundColor: Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }
              Navigator.pushNamed(context, '/residential-booking');
            },
          ),
          const SizedBox(height: 12),
          // Interactive Map Booking Button
          AppButton(
            text: 'Book Now (Interactive Map)',
            color: const Color(0xFF10B981),
            gradientColors: const [
              Color(0xFF10B981),
              Color(0xFF059669),
            ],
            icon: Icons.map_rounded,
            onPressed: () {
              Navigator.pushNamed(context, '/map');
            },
          ),
        ],
      ),
    );
  }

  // Quick Service Categories (Restored 8 categories with premium crisp styling)
  Widget _buildServiceCategories() {
    final categories = [
      {'name': 'Residential', 'icon': Icons.home_rounded, 'color': const Color(0xFF10B981)},
      {'name': 'Commercial', 'icon': Icons.business_rounded, 'color': const Color(0xFFF59E0B)},
      {'name': 'Storage', 'icon': Icons.warehouse_rounded, 'color': const Color(0xFF3B82F6)},
      {'name': 'Logistics', 'icon': Icons.local_shipping_rounded, 'color': const Color(0xFF8B5CF6)},
      {'name': 'International', 'icon': Icons.public_rounded, 'color': const Color(0xFF6366F1)},
      {'name': 'Home Services', 'icon': Icons.handyman_rounded, 'color': const Color(0xFFEF4444)},
      {'name': 'Cashback', 'icon': Icons.wallet_giftcard_rounded, 'color': const Color(0xFF0D9488)},
      {'name': 'Others', 'icon': Icons.grid_view_rounded, 'color': const Color(0xFF94A3B8)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SERVICE CATEGORIES',
          style: TextStyle(
            color: Color(0xFF3B82F6),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 106,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              final color = cat['color'] as Color;

              return GestureDetector(
                onTap: () {
                  if (cat['name'] == 'Residential') {
                    Navigator.pushNamed(context, '/residential-booking');
                  }
                },
                child: Container(
                  width: 96,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1428).withOpacity(0.82),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withOpacity(0.12),
                          border: Border.all(color: color.withOpacity(0.3), width: 1),
                        ),
                        child: Icon(cat['icon'] as IconData, color: color, size: 22),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cat['name'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white, // Crisp high-contrast white text
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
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
                '\$${_calculateEstimate().toStringAsFixed(2)}',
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
                  content: Text('Calculated estimate for $_selectedTruckSize: \$${_calculateEstimate().toStringAsFixed(2)}'),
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

  // Promotions / Offers
  Widget _buildPromotionsSection() {
    final promos = [
      {
        'title': '20% Off First Move',
        'desc': 'Use code WELCOME20 at checkout.',
        'gradient': [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)]
      },
      {
        'title': 'Weekend Discount',
        'desc': 'Save 15% on any moves this weekend.',
        'gradient': [const Color(0xFF0F766E), const Color(0xFF0D9488)]
      },
      {
        'title': 'Referral Rewards',
        'desc': 'Earn \$50 for each referred friend.',
        'gradient': [const Color(0xFF831843), const Color(0xFFDB2777)]
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PROMOTIONS & OFFERS',
          style: TextStyle(
            color: Color(0xFF3B82F6),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 112,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: promos.length,
            itemBuilder: (context, index) {
              final promo = promos[index];
              final gradient = promo['gradient'] as List<Color>;

              return Container(
                width: 270,
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: gradient[0].withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            promo['title'] as String,
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            promo['desc'] as String,
                            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.wallet_giftcard_rounded, size: 36, color: Colors.white30),
                  ],
                ),
              );
            },
          ),
        ),
      ],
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

  // Recent Activity
  Widget _buildRecentActivity() {
    final activities = [
      {'title': 'Office Moving', 'status': 'Completed', 'date': '12 May 2026', 'icon': Icons.business_outlined},
      {'title': 'Saved Address: 12-B Tech Ave', 'status': 'Karachi', 'date': 'Active', 'icon': Icons.location_on_outlined},
      {'title': 'Invoice #INV-209 Paid', 'status': '\$240.00', 'date': '08 May 2026', 'icon': Icons.receipt_long_outlined},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'RECENT ACTIVITY',
          style: TextStyle(
            color: Color(0xFF3B82F6),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: activities.length,
          itemBuilder: (context, index) {
            final act = activities[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0E1428).withOpacity(0.82),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(act['icon'] as IconData, color: const Color(0xFF3B82F6), size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          act['title'] as String,
                          style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          act['date'] as String,
                          style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF181F38),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      act['status'] as String,
                      style: const TextStyle(
                        color: Color(0xFF3B82F6),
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

  // Interactive Simulated Map overlay bottom-sheet dialog
  void _showSimulatedMapDialog(TextEditingController controller, String hint) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A), // Matches premium dark tech map grid
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (context) {
        String searchVal = '';
        String selectedLocation = '';
        double selectedDistance = 15.0;
        final list = [
          {'name': 'Clifton Beach, Karachi 🌊', 'dist': 12.0},
          {'name': 'DHA Phase 6, Karachi 📍', 'dist': 8.0},
          {'name': 'PECHS Block 3, Karachi 🏠', 'dist': 16.0},
          {'name': 'Gulshan-e-Iqbal, Karachi 🏢', 'dist': 24.0},
          {'name': 'Bahria Town, Karachi 🏰', 'dist': 48.0},
        ];

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle bar
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SELECT $hint'.toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF3B82F6),
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Karachi Active Area Coverage',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Simulated neon tech vector map grid
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF070B19),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.5),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        children: [
                          // Vector city street lines
                          Positioned.fill(
                            child: CustomPaint(
                              painter: MapGridPainter(
                                selected: selectedLocation.isNotEmpty,
                              ),
                            ),
                          ),

                          // pulsing radar ping marker if address chosen
                          if (selectedLocation.isNotEmpty)
                            const Center(
                              child: PulseMarkerWidget(),
                            ),

                          // Address pin prompt overlay
                          Positioned(
                            bottom: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F172A).withOpacity(0.85),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white.withOpacity(0.08)),
                              ),
                              child: Text(
                                selectedLocation.isEmpty
                                    ? '📍 Tap Karachi location below to place pin...'
                                    : '📍 Pin Placed: ${selectedLocation.split(',')[0]}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Search Address Input
                  TextField(
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search address in Karachi...',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF3B82F6)),
                      filled: true,
                      fillColor: const Color(0xFF181F38),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                      ),
                    ),
                    onChanged: (val) {
                      setModalState(() {
                        searchVal = val;
                      });
                    },
                  ),

                  const SizedBox(height: 18),

                  // Suggestions Header
                  const Text(
                    'POPULAR MOVING HUBS',
                    style: TextStyle(
                      color: Color(0xFF93C5FD),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Moving hubs list
                  Expanded(
                    child: ListView.builder(
                      itemCount: list.length,
                      physics: const BouncingScrollPhysics(),
                      itemBuilder: (context, idx) {
                        final item = list[idx];
                        final name = item['name'] as String;
                        final dist = item['dist'] as double;
                        final isSelected = selectedLocation == name;

                        if (searchVal.isNotEmpty && !name.toLowerCase().contains(searchVal.toLowerCase())) {
                          return const SizedBox.shrink();
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF2563EB).withOpacity(0.12) : const Color(0xFF181F38).withOpacity(0.6),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF3B82F6) : Colors.white.withOpacity(0.06),
                              width: isSelected ? 1.5 : 1.2,
                            ),
                          ),
                          child: ListTile(
                            leading: Icon(
                              Icons.location_on_rounded,
                              color: isSelected ? const Color(0xFF3B82F6) : Colors.white.withOpacity(0.4),
                              size: 20,
                            ),
                            title: Text(
                              name,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white.withOpacity(0.9),
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              'Estimated distance: $dist km',
                              style: TextStyle(
                                color: isSelected ? const Color(0xFF93C5FD) : Colors.white.withOpacity(0.5),
                                fontSize: 11.5,
                              ),
                            ),
                            trailing: isSelected
                                ? const Icon(Icons.check_circle_rounded, color: Color(0xFF3B82F6), size: 20)
                                : const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 12),
                            onTap: () {
                              setModalState(() {
                                selectedLocation = name;
                                selectedDistance = dist;
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Confirm button
                  AppButton(
                    text: selectedLocation.isEmpty ? 'Select Location above' : 'Confirm & Apply Location',
                    color: selectedLocation.isEmpty ? Colors.white24 : const Color(0xFF2563EB),
                    gradientColors: selectedLocation.isEmpty
                        ? null
                        : const [
                            Color(0xFF2563EB),
                            Color(0xFF1D4ED8),
                          ],
                    onPressed: () {
                      if (selectedLocation.isEmpty) return;
                      setState(() {
                        controller.text = selectedLocation;
                        _distanceKm = selectedDistance; // Dynamically updates estimator distance!
                      });
                      Navigator.pop(context);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('📍 $hint set to $selectedLocation. Estimator updated to ${selectedDistance.round()} km!'),
                          backgroundColor: const Color(0xFF0D9488),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCardInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF3B82F6), size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => _showSimulatedMapDialog(controller, hint),
            child: AbsorbPointer(
              child: TextField(
                controller: controller,
                readOnly: true,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.36), fontSize: 14, fontWeight: FontWeight.normal),
                  filled: true,
                  fillColor: const Color(0xFF181F38), // High contrast field background
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Custom painter to draw illuminated abstract grid streets
class MapGridPainter extends CustomPainter {
  final bool selected;
  MapGridPainter({required this.selected});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1.0;

    final roadPaint = Paint()
      ..color = const Color(0xFF2563EB).withOpacity(0.12)
      ..strokeWidth = 4.0;

    final highwayPaint = Paint()
      ..color = const Color(0xFF2563EB).withOpacity(0.24)
      ..strokeWidth = 6.0;

    // Draw grid lines
    const spacing = 20.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw abstract streets
    canvas.drawLine(Offset(0, size.height * 0.4), Offset(size.width, size.height * 0.4), roadPaint);
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.75, 0), Offset(size.width * 0.75, size.height), roadPaint);

    // Thick main highway crossing
    canvas.drawLine(Offset(0, size.height * 0.1), Offset(size.width, size.height * 0.9), highwayPaint);

    // If address selected, draw glowing emerald vector path connecting pins
    if (selected) {
      final routePaint = Paint()
        ..color = const Color(0xFF10B981) // Glowing path
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      final path = Path();
      path.moveTo(size.width * 0.3, size.height * 0.4);
      path.lineTo(size.width * 0.5, size.height * 0.4);
      path.lineTo(size.width * 0.5, size.height * 0.55);
      path.lineTo(size.width * 0.75, size.height * 0.55);

      canvas.drawPath(path, routePaint);

      // Start Node (Pickup)
      final startPaint = Paint()..color = const Color(0xFF10B981);
      final startOuterPaint = Paint()..color = const Color(0xFF10B981).withOpacity(0.25);
      canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.4), 6, startPaint);
      canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.4), 12, startOuterPaint);

      // End Node (Dropoff)
      final endPaint = Paint()..color = const Color(0xFFEF4444);
      final endOuterPaint = Paint()..color = const Color(0xFFEF4444).withOpacity(0.25);
      canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.55), 6, endPaint);
      canvas.drawCircle(Offset(size.width * 0.75, size.height * 0.55), 12, endOuterPaint);
    }
  }

  @override
  bool shouldRepaint(covariant MapGridPainter oldDelegate) => oldDelegate.selected != selected;
}

// Glowing Radar Ping Beacon animation
class PulseMarkerWidget extends StatefulWidget {
  const PulseMarkerWidget({super.key});

  @override
  State<PulseMarkerWidget> createState() => _PulseMarkerWidgetState();
}

class _PulseMarkerWidgetState extends State<PulseMarkerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 70 * _controller.value,
              height: 70 * _controller.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2563EB).withOpacity(1.0 - _controller.value),
              ),
            ),
            Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF3B82F6),
                boxShadow: [
                  BoxShadow(color: Colors.white, blurRadius: 4),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
