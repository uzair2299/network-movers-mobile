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

  // Step 2 - Main Booking Card States
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  String _selectedMoveSize = 'Studio';
  final List<String> _moveSizes = ['Studio', '1 Bedroom', 'Office', 'Full House'];

  // Step 5 - Price Estimator States
  String _selectedTruckSize = 'Medium Truck';
  double _distanceKm = 15.0;

  // Step 4 - Active Booking State
  bool _hasActiveBooking = true;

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
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AppTheme.darkAuthGradient,
        ),
        child: Stack(
          children: [
            // High-resolution premium background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/auth_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // Dark translucent overlay to ensure absolute readability and high-contrast
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.78),
              ),
            ),

            // Dynamic digital Plexus Network animation background
            const Positioned.fill(
              child: PlexusBackgroundWidget(),
            ),

            // Ambient glowing radial spotlight
            Positioned(
              top: -120,
              left: -50,
              width: 350,
              height: 350,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.premiumIndigo.withOpacity(0.2),
                      AppTheme.premiumIndigo.withOpacity(0.0),
                    ],
                  ),
                ),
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

                      // 1. Header Section
                      _buildHeader(),

                      const SizedBox(height: 24),

                      // 2. Main Booking Card (Most Important Focus)
                      _buildMainBookingCard(),

                      const SizedBox(height: 28),

                      // 4. Active Booking Section (Ongoing Move)
                      if (_hasActiveBooking) ...[
                        _buildActiveBookingWidget(),
                        const SizedBox(height: 28),
                      ],

                      // 3. Quick Service Categories
                      _buildServiceCategories(),

                      const SizedBox(height: 28),

                      // 5. Price Estimation Widget
                      _buildPriceEstimatorWidget(),

                      const SizedBox(height: 28),

                      // 6. Promotions / Offers
                      _buildPromotionsSection(),

                      const SizedBox(height: 28),

                      // 7. Trust Indicators
                      _buildTrustIndicators(),

                      const SizedBox(height: 28),

                      // 8. Recent Activity
                      _buildRecentActivity(),

                      const SizedBox(height: 100), // Spacing for floating Bottom Nav
                    ],
                  ),
                ),
              ),
            ),

            // Translucent Glass Bottom Navigation
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: _buildGlassBottomNav(),
            ),
          ],
        ),
      ),
    );
  }

  // 1. Header Section
  Widget _buildHeader() {
    return Row(
      children: [
        // User Profile Pic with Navigation
        GestureDetector(
          onTap: () => Navigator.pushNamed(context, '/profile'),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.premiumIndigo.withOpacity(0.5), width: 1.5),
            ),
            child: const CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.premiumIndigo,
              child: Text(
                'U',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // Title and Location information
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${_getGreeting()}, Uzair',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text('👋', style: TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: AppTheme.premiumIndigo, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'Karachi, Pakistan',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.55),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Notifications action
        Stack(
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('No new notifications.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
            ),
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                width: 8,
                height: 8,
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

  // 2. Main Booking Card (Most Important Focus)
  Widget _buildMainBookingCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.darkInputBg.withOpacity(0.7),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 12),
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
              color: AppTheme.premiumIndigo,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 18),

          // Pickup Field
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

          // Move Size Dropdown Widget
          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: AppTheme.premiumTextSecondary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.darkInputBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.darkInputBorder, width: 1.2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedMoveSize,
                      dropdownColor: const Color(0xFF0F1528),
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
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
            color: AppTheme.premiumIndigo,
            gradientColors: const [
              AppTheme.premiumIndigo,
              Color(0xFF4C51BF),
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
        ],
      ),
    );
  }

  // 3. Quick Service Categories
  Widget _buildServiceCategories() {
    final categories = [
      {'name': 'Residential', 'icon': Icons.home_rounded, 'color': Colors.green},
      {'name': 'Commercial', 'icon': Icons.business_rounded, 'color': Colors.orange},
      {'name': 'Storage', 'icon': Icons.warehouse_rounded, 'color': Colors.blue},
      {'name': 'Logistics', 'icon': Icons.local_shipping_rounded, 'color': Colors.purple},
      {'name': 'International', 'icon': Icons.public_rounded, 'color': Colors.indigo},
      {'name': 'Home Services', 'icon': Icons.handyman_rounded, 'color': Colors.red},
      {'name': 'Cashback', 'icon': Icons.wallet_giftcard_rounded, 'color': Colors.teal},
      {'name': 'Others', 'icon': Icons.grid_view_rounded, 'color': Colors.grey},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'SERVICE CATEGORIES',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 104,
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
                    color: AppTheme.darkInputBg.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.darkInputBorder.withOpacity(0.5), width: 1.2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withOpacity(0.12),
                          border: Border.all(color: color.withOpacity(0.4), width: 1),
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
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w750,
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

  // 4. Active Booking Section
  Widget _buildActiveBookingWidget() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0D9488).withOpacity(0.15),
            AppTheme.premiumIndigo.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF0D9488).withOpacity(0.3),
          width: 1.5,
        ),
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
                      color: Color(0xFF0D9488),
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
                  color: const Color(0xFF0D9488).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'ETA: 12 MINS',
                  style: TextStyle(color: Color(0xFF0D9488), fontSize: 10, fontWeight: FontWeight.bold),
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
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mover: Alex Carter • Toyota Dyna Hino',
                      style: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 12, fontWeight: FontWeight.w500),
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
                  textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 5. Price Estimation Widget
  Widget _buildPriceEstimatorWidget() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.darkInputBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.darkInputBorder, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PRICE ESTIMATOR',
            style: TextStyle(
              color: AppTheme.premiumTextSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 16),

          // Select Truck Size
          const Text(
            'Select Truck Size',
            style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.darkInputBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.darkInputBorder, width: 1.2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedTruckSize,
                dropdownColor: const Color(0xFF0F1528),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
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
                style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              Text(
                '${_distanceKm.round()} km',
                style: const TextStyle(color: AppTheme.premiumIndigo, fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.premiumIndigo,
              inactiveTrackColor: AppTheme.darkInputBorder,
              thumbColor: Colors.white,
              overlayColor: AppTheme.premiumIndigo.withOpacity(0.12),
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

          // Real-time calculated price row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimated Price',
                style: TextStyle(color: AppTheme.premiumTextSecondary, fontSize: 13, fontWeight: FontWeight.w600),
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
            color: AppTheme.premiumIndigo,
            gradientColors: const [
              AppTheme.premiumIndigo,
              Color(0xFF4C51BF),
            ],
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Calculated estimate for $_selectedTruckSize: \$${_calculateEstimate().toStringAsFixed(2)}'),
                  backgroundColor: AppTheme.premiumIndigo,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // 6. Promotions / Offers
  Widget _buildPromotionsSection() {
    final promos = [
      {
        'title': '20% Off First Move',
        'desc': 'Use code WELCOME20 at checkout.',
        'gradient': [const Color(0xFF6D28D9), const Color(0xFF8B5CF6)]
      },
      {
        'title': 'Weekend Discount',
        'desc': 'Save 15% on any moves this weekend.',
        'gradient': [const Color(0xFF0F766E), const Color(0xFF0D9488)]
      },
      {
        'title': 'Referral Rewards',
        'desc': 'Earn \$50 for each successfully referred friend.',
        'gradient': [const Color(0xFFBE185D), const Color(0xFFEC4899)]
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PROMOTIONS & OFFERS',
          style: TextStyle(
            color: AppTheme.premiumTextSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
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
                      color: gradient[0].withOpacity(0.3),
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
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            promo['desc'] as String,
                            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11, fontWeight: FontWeight.w500),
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

  // 7. Trust Indicators
  Widget _buildTrustIndicators() {
    final trustItems = [
      {'label': 'Verified Movers', 'icon': Icons.verified_user_outlined},
      {'label': 'Insurance Protection', 'icon': Icons.security_outlined},
      {'label': 'Real-Time Tracking', 'icon': Icons.map_outlined},
      {'label': 'Secure Payments', 'icon': Icons.credit_card_outlined},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: AppTheme.darkInputBg.withOpacity(0.3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.darkInputBorder.withOpacity(0.4), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4.0),
            child: Text(
              'TRUST & CREDIBILITY',
              style: TextStyle(
                color: AppTheme.premiumTextSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w800,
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
                  color: AppTheme.darkInputBg.withOpacity(0.45),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.darkInputBorder.withOpacity(0.3), width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF0D9488), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item['label'] as String,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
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

  // 8. Recent Activity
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
            color: AppTheme.premiumTextSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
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
                color: AppTheme.darkInputBg.withOpacity(0.4),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.darkInputBorder.withOpacity(0.3), width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.premiumIndigo.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(act['icon'] as IconData, color: AppTheme.premiumIndigo, size: 20),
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
                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1528),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      act['status'] as String,
                      style: const TextStyle(
                        color: AppTheme.premiumTextSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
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

  // Floating Glass Bottom Bar
  Widget _buildGlassBottomNav() {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1020).withOpacity(0.85),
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
              color: isActive ? AppTheme.premiumIndigo : Colors.white.withOpacity(0.45),
              size: 24,
            ),
            const SizedBox(height: 5),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white.withOpacity(0.45),
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w900 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.premiumTextSecondary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 14),
              filled: true,
              fillColor: AppTheme.darkInputBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.darkInputBorder, width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppTheme.darkInputFocusedBorder, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
