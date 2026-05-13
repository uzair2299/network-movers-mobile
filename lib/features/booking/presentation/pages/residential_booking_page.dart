import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';

class ResidentialBookingPage extends StatefulWidget {
  const ResidentialBookingPage({super.key});

  @override
  State<ResidentialBookingPage> createState() => _ResidentialBookingPageState();
}

class _ResidentialBookingPageState extends State<ResidentialBookingPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 5; // Consolidated steps

  // State data
  String selectedPropertyType = 'Apartment';
  String selectedPropertySize = '2 Bedroom';
  DateTime selectedDate = DateTime.now().add(const Duration(days: 7));
  String selectedTimeSlot = 'Morning';
  List<String> selectedAddons = [];
  String selectedTruck = 'Medium Truck';
  String selectedPackage = 'Standard';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Book Your Move'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: _prevStep),
        actions: [
          IconButton(icon: const Icon(Icons.more_horiz_rounded), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (index) => setState(() => _currentStep = index),
              children: [
                _buildPropertyStep(),
                _buildScheduleStep(),
                _buildAddonsStep(),
                _buildTruckPackageStep(),
                _buildReviewPaymentStep(),
              ],
            ),
          ),
          _buildActionBottomBar(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: Container(
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.primaryColor : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
                boxShadow: isActive ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 10)] : null,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildActionBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))],
      ),
      child: Row(
        children: [
          if (_currentStep == 4) ...[
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Total Estimate', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                Text('\$425.00', style: TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(width: 24),
          ],
          Expanded(
            child: AppButton(
              text: _currentStep == 4 ? 'Confirm & Pay' : 'Next Step',
              onPressed: _nextStep,
            ),
          ),
        ],
      ),
    );
  }

  // --- CONSOLIDATED STEPS ---

  Widget _buildPropertyStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Property Type'),
          const SizedBox(height: 16),
          _buildSelectionGrid(
            ['Apartment', 'Villa', 'House', 'Studio', 'Townhouse', 'Penthouse'],
            selectedPropertyType,
            (val) => setState(() => selectedPropertyType = val),
          ),
          const SizedBox(height: 32),
          _buildSectionTitle('Property Size'),
          const SizedBox(height: 16),
          _buildCounterSelection(
            ['Studio', '1 BR', '2 BR', '3 BR', '4+ BR'],
            selectedPropertySize,
            (val) => setState(() => selectedPropertySize = val),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Move Date'),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(24),
            ),
            child: CalendarDatePicker(
              initialDate: selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onDateChanged: (date) => setState(() => selectedDate = date),
            ),
          ),
          const SizedBox(height: 32),
          _buildSectionTitle('Time Window'),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildModernChip('Morning', Icons.wb_sunny_rounded, selectedTimeSlot == 'Morning'),
              _buildModernChip('Afternoon', Icons.wb_cloudy_rounded, selectedTimeSlot == 'Afternoon'),
              _buildModernChip('Evening', Icons.dark_mode_rounded, selectedTimeSlot == 'Evening'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddonsStep() {
    final addons = [
      {'name': 'Full Packing', 'price': '\$100', 'icon': Icons.inventory_2_rounded, 'desc': 'Complete bubble wrap + boxing'},
      {'name': 'Dismantling', 'price': '\$50', 'icon': Icons.build_circle_rounded, 'desc': 'Beds, wardrobes & dining tables'},
      {'name': 'Handyman', 'price': '\$80', 'icon': Icons.handyman_rounded, 'desc': 'TV mounting + Curtain installation'},
      {'name': 'Premium Insurance', 'price': '\$30', 'icon': Icons.verified_user_rounded, 'desc': 'Coverage up to \$10,000'},
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: addons.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildSectionTitle('Available Add-ons');
        final item = addons[index - 1];
        final isSelected = selectedAddons.contains(item['name']);
        return _buildRichSelectionCard(item, isSelected);
      },
    );
  }

  Widget _buildTruckPackageStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Vehicle Selection'),
          const SizedBox(height: 16),
          _buildHorizontalTruckList(),
          const SizedBox(height: 32),
          _buildSectionTitle('Service Package'),
          const SizedBox(height: 16),
          _buildPackageSelector(),
        ],
      ),
    );
  }

  Widget _buildReviewPaymentStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Review Details'),
          const SizedBox(height: 16),
          _buildDetailedSummaryCard(),
          const SizedBox(height: 32),
          _buildSectionTitle('Payment Method'),
          const SizedBox(height: 16),
          _buildPaymentSelector(),
        ],
      ),
    );
  }

  // --- RICH COMPONENT WIDGETS ---

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textPrimary, letterSpacing: -0.5),
    );
  }

  Widget _buildSelectionGrid(List<String> items, String selected, Function(String) onSelect) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.2,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = selected == item;
        return GestureDetector(
          onTap: () => onSelect(item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryColor : AppTheme.softCyan,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.transparent),
            ),
            child: Center(
              child: Text(
                item,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppTheme.primaryColor,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCounterSelection(List<String> items, String selected, Function(String) onSelect) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: AppTheme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.map((item) {
          final isSelected = selected == item;
          return GestureDetector(
            onTap: () => onSelect(item),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Text(
                item,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildModernChip(String label, IconData icon, bool isActive) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedTimeSlot = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isActive ? AppTheme.primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isActive ? AppTheme.primaryColor : Colors.grey.shade200),
            boxShadow: isActive ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.2), blurRadius: 10)] : null,
          ),
          child: Column(
            children: [
              Icon(icon, color: isActive ? Colors.white : AppTheme.primaryColor),
              const SizedBox(height: 8),
              Text(label, style: TextStyle(color: isActive ? Colors.white : AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRichSelectionCard(Map<String, dynamic> item, bool isSelected) {
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            selectedAddons.remove(item['name']);
          } else {
            selectedAddons.add(item['name'] as String);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.softCyan : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade100, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: isSelected ? AppTheme.primaryColor : AppTheme.softCyan, borderRadius: BorderRadius.circular(16)),
              child: Icon(item['icon'] as IconData, color: isSelected ? Colors.white : AppTheme.primaryColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item['name'] as String, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                  Text(item['desc'] as String, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            Text(item['price'] as String, style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryColor)),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalTruckList() {
    final trucks = [
      {'name': 'Small Truck', 'capacity': '1.5 Ton', 'img': Icons.local_shipping_rounded},
      {'name': 'Medium Truck', 'capacity': '3 Ton', 'img': Icons.local_shipping_rounded},
      {'name': 'Large Truck', 'capacity': '5 Ton', 'img': Icons.local_shipping_rounded},
    ];

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: trucks.length,
        itemBuilder: (context, index) {
          final item = trucks[index];
          final isSelected = selectedTruck == item['name'];
          return GestureDetector(
            onTap: () => setState(() => selectedTruck = item['name'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 140,
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : AppTheme.softPurple,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item['img'] as IconData, size: 40, color: isSelected ? Colors.white : AppTheme.primaryColor),
                  const SizedBox(height: 12),
                  Text(item['name'] as String, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppTheme.textPrimary, fontSize: 13)),
                  Text(item['capacity'] as String, style: TextStyle(color: isSelected ? Colors.white70 : AppTheme.textSecondary, fontSize: 11)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPackageSelector() {
    final packages = ['Basic', 'Standard', 'Premium', 'VIP'];
    return Row(
      children: packages.map((p) {
        final isSelected = selectedPackage == p;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => selectedPackage = p),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade200),
              ),
              child: Center(
                child: Text(
                  p,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDetailedSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.softCyan,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        children: [
          _buildDetailRow(Icons.apartment_rounded, 'From', 'Marina Heights, Tower A'),
          _buildDetailRow(Icons.location_on_rounded, 'To', 'Downtown Residences, G2'),
          const Divider(height: 32, color: Colors.white),
          _buildDetailRow(Icons.calendar_month_rounded, 'Date', 'Tuesday, 24 May 2026'),
          _buildDetailRow(Icons.timer_rounded, 'Time', '09:00 AM - 12:00 PM'),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _buildPaymentSelector() {
    return Column(
      children: [
        _buildPaymentItem('Network Pay (Wallet)', Icons.account_balance_wallet_rounded, true),
        const SizedBox(height: 12),
        _buildPaymentItem('Credit Card', Icons.credit_card_rounded, false),
        const SizedBox(height: 12),
        _buildPaymentItem('Apple Pay', Icons.apple_rounded, false),
      ],
    );
  }

  Widget _buildPaymentItem(String label, IconData icon, bool isActive) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isActive ? AppTheme.primaryColor : Colors.grey.shade100, width: 2),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.textPrimary),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          if (isActive) const Icon(Icons.check_circle_rounded, color: AppTheme.primaryColor),
        ],
      ),
    );
  }
}
