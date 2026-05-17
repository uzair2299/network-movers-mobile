import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/core/widgets/glass_container.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';
import '../../domain/entities/inventory_item.dart';

class ResidentialBookingPage extends StatefulWidget {
  const ResidentialBookingPage({super.key});

  @override
  State<ResidentialBookingPage> createState() => _ResidentialBookingPageState();
}

class _ResidentialBookingPageState extends State<ResidentialBookingPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 6; // Increased for Slot and Payment

  // Inventory State
  List<InventoryItem> items = List.from(masterInventory);
  String selectedCategory = 'Bedroom';

  // Logistics State
  String pickupLocation = 'Marina Heights, Tower A';
  String dropoffLocation = 'Downtown Residences, G2';
  int pickupFloor = 0;
  int dropoffFloor = 0;
  bool hasElevator = true;
  DateTime selectedDate = DateTime.now().add(const Duration(days: 7));
  String? selectedTimeSlot;

  // Services State
  bool includePacking = true;
  bool includeAssembly = true;
  bool includeStorage = false;

  // --- CALCULATION ENGINE ---

  double get totalItemCost => items.fold(0, (sum, item) => sum + (item.basePrice * item.quantity));
  double get totalPackingCost => includePacking ? items.fold(0, (sum, item) => sum + (item.packingPrice * item.quantity)) : 0;
  double get totalLaborFactor => items.fold(0, (sum, item) => sum + (item.laborFactor * item.quantity));
  double get totalVolume => items.fold(0, (sum, item) => sum + (item.volumeCft * item.quantity));
  
  double get laborCharges => (totalLaborFactor * 150) + (pickupFloor * 100) + (dropoffFloor * 100);
  double get distanceCharges => 500;
  double get floorCharges => (!hasElevator) ? (pickupFloor + dropoffFloor) * 200 : 0;
  
  double get finalQuote => totalItemCost + totalPackingCost + laborCharges + distanceCharges + floorCharges;

  String get recommendedTruck => totalVolume < 200 ? 'Pickup Truck' : (totalVolume < 600 ? 'Medium Box Truck' : 'Large 5-Ton Truck');
  int get recommendedCrew => (totalLaborFactor / 2).ceil().clamp(2, 6);

  // --- ACTIONS ---

  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      _pageController.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOutQuart);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      _pageController.previousPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOutQuart);
    } else {
      Navigator.pop(context);
    }
  }

  void _showContactRepresentative() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0E1428),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: const Color(0xFF2563EB).withOpacity(0.3), width: 1.5),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.support_agent_rounded, size: 60, color: Color(0xFF60A5FA)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Query Received!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(
              'We have received your custom request. A premium support coordinator will contact you shortly to lock in details. Thank you.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white.withOpacity(0.6), height: 1.4, fontSize: 13),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Back to Home',
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19), // Match dark base theme
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // 1. Digital background art
            Positioned.fill(
              child: Image.asset(
                'assets/images/dashboard_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Drifting blue plexus
            Positioned.fill(
              child: PlexusBackgroundWidget(
                color: const Color(0xFF2563EB).withOpacity(0.35),
              ),
            ),

            // 3. Deep space masking
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.86),
              ),
            ),

            // 4. Main Scrollable Engine Workspace
            SafeArea(
              child: Column(
                children: [
                  _buildHeaderAppBar(),
                  _buildProgressBar(),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      onPageChanged: (i) => setState(() => _currentStep = i),
                      children: [
                        _buildInventoryStep(),
                        _buildLogisticsStep(),
                        _buildServicesStep(),
                        _buildQuoteSummaryStep(),
                        _buildSlotSelectionStep(),
                        _buildPaymentStep(),
                      ],
                    ),
                  ),
                  _buildBottomAction(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: _prevStep,
          ),
          const Text(
            'MOVE QUOTE ENGINE',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(width: 48), // Balancing spacer
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF2563EB) : Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: const Color(0xFF2563EB).withOpacity(0.5),
                          blurRadius: 6,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomAction() {
    final bottomBg = const Color(0xFF0E1428).withOpacity(0.96);
    final borderDec = Border(top: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2));

    if (_currentStep == 3) {
      return Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        decoration: BoxDecoration(color: bottomBg, border: borderDec),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _showContactRepresentative,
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
        text: _currentStep == 5 ? 'Process Payment of \$${finalQuote.toInt()}' : 'Continue Journey',
        onPressed: () {
          if (_currentStep == 5) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: const Color(0xFF0E1428),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: const Color(0xFF10B981).withOpacity(0.3), width: 1.5),
                ),
                title: const Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 24),
                    SizedBox(width: 10),
                    Text('Move Confirmed!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                  ],
                ),
                content: Text(
                  'Your premium move quote has been registered successfully. Booking #NM-9824 is assigned to driver Alex Carter.',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), height: 1.4, fontSize: 13),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false),
                    child: const Text('Return to Dashboard', style: TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            );
          } else {
            _nextStep();
          }
        },
      ),
    );
  }

  // --- STEP 1: HOUSEHOLD INVENTORY ---
  Widget _buildInventoryStep() {
    final categories = ['Bedroom', 'Living Room', 'Electronics', 'Boxes'];
    final filteredItems = items.where((item) => item.category == selectedCategory).toList();
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Select Household Items',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
            ),
          ),
        ),
        _buildCategoryTabs(categories),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            physics: const BouncingScrollPhysics(),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) => _buildItemCard(filteredItems[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs(List<String> categories) {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final isActive = selectedCategory == categories[index];
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = categories[index]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isActive ? const Color(0xFF2563EB) : const Color(0xFF0E1428).withOpacity(0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isActive ? const Color(0xFF3B82F6) : Colors.white.withOpacity(0.06),
                  width: 1.2,
                ),
              ),
              child: Center(
                child: Text(
                  categories[index],
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isActive ? Colors.white : Colors.white.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildItemCard(InventoryItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(0.85),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withOpacity(0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.2), width: 1),
            ),
            child: Icon(item.icon, color: const Color(0xFF60A5FA), size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.volumeCft.toInt()} CFT | \$${item.basePrice.toInt()}',
                  style: TextStyle(color: Colors.white.withOpacity(0.46), fontSize: 11.5, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          Row(
            children: [
              _qtyBtn(Icons.remove, () => setState(() { if (item.quantity > 0) item.quantity--; })),
              SizedBox(width: 32, child: Center(child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14)))),
              _qtyBtn(Icons.add, () => setState(() => item.quantity++)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFF2563EB).withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.25), width: 1),
          ),
          child: Icon(icon, color: const Color(0xFF60A5FA), size: 16),
        ),
      );

  // --- STEP 2: LOGISTICS ---
  Widget _buildLogisticsStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Move Logistics Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),
          _buildLocationField('Pickup Location Address', Icons.location_on_rounded, pickupLocation),
          const SizedBox(height: 14),
          _buildLocationField('Drop-off Location Destination', Icons.flag_rounded, dropoffLocation),
          const SizedBox(height: 24),
          _buildFloorSelection(),
          const SizedBox(height: 24),
          _buildElevatorToggle(),
        ],
      ),
    );
  }

  Widget _buildElevatorToggle() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1428).withOpacity(0.85),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
        ),
        child: Row(
          children: [
            const Icon(Icons.elevator_rounded, color: Color(0xFF60A5FA)),
            const SizedBox(width: 16),
            const Expanded(
              child: Text(
                'Service Elevator Available?',
                style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 13.5),
              ),
            ),
            Switch(
              value: hasElevator,
              onChanged: (v) => setState(() => hasElevator = v),
              activeColor: const Color(0xFF2563EB),
            ),
          ],
        ),
      );

  Widget _buildLocationField(String label, IconData icon, String value) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1428).withOpacity(0.85),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF60A5FA)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _buildFloorSelection() => Row(
        children: [
          Expanded(child: _buildFloorCounter('Pickup Floor Level', pickupFloor, (v) => setState(() => pickupFloor = v))),
          const SizedBox(width: 16),
          Expanded(child: _buildFloorCounter('Drop-off Floor Level', dropoffFloor, (v) => setState(() => dropoffFloor = v))),
        ],
      );

  Widget _buildFloorCounter(String label, int value, Function(int) onChange) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Colors.white)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0E1428).withOpacity(0.85),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () { if (value > 0) onChange(value - 1); },
                  child: const Icon(Icons.remove, size: 18, color: Colors.white70),
                ),
                Text('$value', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14)),
                GestureDetector(
                  onTap: () => onChange(value + 1),
                  child: const Icon(Icons.add, size: 18, color: Colors.white70),
                ),
              ],
            ),
          )
        ],
      );

  // --- STEP 3: CUSTOM SERVICES ---
  Widget _buildServicesStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Custom Packing Options', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),
          _serviceTile('Professional Full Packing Service', Icons.inventory_2_rounded, includePacking, (v) => setState(() => includePacking = v)),
          const SizedBox(height: 10),
          _serviceTile('Furniture Assembly & Placement', Icons.build_rounded, includeAssembly, (v) => setState(() => includeAssembly = v)),
          const SizedBox(height: 10),
          _serviceTile('Logistics Short-Term Storage Unit', Icons.warehouse_rounded, includeStorage, (v) => setState(() => includeStorage = v)),
        ],
      ),
    );
  }

  Widget _serviceTile(String title, IconData icon, bool val, Function(bool) onChange) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E1428).withOpacity(0.85),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF60A5FA), size: 20),
          ),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13.5),
          ),
          trailing: Switch(
            value: val,
            onChanged: onChange,
            activeColor: const Color(0xFF2563EB),
          ),
        ),
      );

  // --- STEP 4: FINAL QUOTE SUMMARY ---
  Widget _buildQuoteSummaryStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Instant Price Estimate', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),
          _costRow('Item Quantity Valuation', totalItemCost),
          _costRow('Custom Packing & Wrap Charges', totalPackingCost),
          _costRow('Labor & Professional Movers Handling', laborCharges),
          _costRow('Standard Transit Distance Fee', distanceCharges),
          _costRow('Floor Navigation Surcharges', floorCharges),
          const Divider(height: 32, color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL ESTIMATED QUOTE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF93C5FD))),
              Text(
                '\$${finalQuote.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: Color(0xFF10B981)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          _estimationCard('Recommended Mover Truck Size', recommendedTruck, Icons.local_shipping_rounded),
        ],
      ),
    );
  }

  Widget _costRow(String label, double val) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
            Text(
              '\$${val.toInt()}',
              style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14),
            ),
          ],
        ),
      );

  Widget _estimationCard(String label, String value, IconData icon) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0E1428).withOpacity(0.85),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF2563EB).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFF60A5FA), size: 20),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ],
        ),
      );

  // --- STEP 5: TIME SLOT SELECTION ---
  Widget _buildSlotSelectionStep() {
    final slots = ['08:00 AM', '10:30 AM', '01:00 PM', '03:30 PM', '06:00 PM'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Move Time Window', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),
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
                  '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Simulated picking a calendar date...'), behavior: SnackBarBehavior.floating),
                    );
                  },
                  child: const Text('Change Date', style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text('Available Booking Slots', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.white)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: slots.map((slot) {
              final isSelected = selectedTimeSlot == slot;
              return GestureDetector(
                onTap: () => setState(() => selectedTimeSlot = slot),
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
                      fontSize: 12.5,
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

  // --- STEP 6: PAYMENT PLATFORM ---
  Widget _buildPaymentStep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Secure Checkout Summary', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 20),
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
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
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
                const Text('•••• •••• •••• 4582', style: TextStyle(color: Colors.white70, fontSize: 15, letterSpacing: 2.5, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text('Select Billing Source', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 14)),
          const SizedBox(height: 14),
          _paymentTile('Credit / Debit Platinum Card', Icons.credit_card_rounded, true),
          const SizedBox(height: 10),
          _paymentTile('Secure Digital Wallet Transfer', Icons.wallet_rounded, false),
          const SizedBox(height: 10),
          _paymentTile('Direct Bank Wire Transfer', Icons.account_balance_rounded, false),
        ],
      ),
    );
  }

  Widget _paymentTile(String title, IconData icon, bool isSelected) => Container(
        decoration: BoxDecoration(
          color: const Color(0xFF0E1428).withOpacity(0.85),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          leading: Icon(icon, color: const Color(0xFF60A5FA), size: 20),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13.5),
          ),
          trailing: Radio(
            value: isSelected,
            groupValue: true,
            onChanged: (v) {},
            activeColor: const Color(0xFF2563EB),
          ),
        ),
      );
}
