import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/core/widgets/app_button.dart';
import 'package:network_mover/core/widgets/glass_container.dart';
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.support_agent_rounded, size: 80, color: AppTheme.primaryColor),
            const SizedBox(height: 24),
            const Text('Query Received!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text(
              'We have received your query. Our representative will contact you shortly. Thank you for choosing us.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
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
      backgroundColor: Colors.white,
      appBar: _buildAppBar(),
      body: Column(
        children: [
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
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Move Quote Engine'),
      leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18), onPressed: _prevStep),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: List.generate(_totalSteps, (index) {
          final isActive = index <= _currentStep;
          return Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.primaryColor : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomAction() {
    if (_currentStep == 3) {
      return Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))]),
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: _showContactRepresentative,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppTheme.primaryColor)),
                ),
                child: const Text('Contact Representative', style: TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.bold)),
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
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))]),
      child: AppButton(
        text: _currentStep == 5 ? 'Pay \$${finalQuote.toInt()}' : 'Continue',
        onPressed: () {
          if (_currentStep == 5) {
             showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Success!'),
                content: const Text('Your booking and payment have been processed successfully.'),
                actions: [TextButton(onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (route) => false), child: const Text('OK'))],
              ),
            );
          } else {
            _nextStep();
          }
        },
      ),
    );
  }

  // --- STEP 1, 2, 3 (Existing) ---
  Widget _buildInventoryStep() {
    final categories = ['Bedroom', 'Living Room', 'Electronics', 'Boxes'];
    final filteredItems = items.where((item) => item.category == selectedCategory).toList();
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, 10),
          child: Text('Select Household Items', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        ),
        _buildCategoryTabs(categories),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) => _buildItemCard(filteredItems[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs(List<String> categories) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 10),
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
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(color: isActive ? AppTheme.primaryColor : const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(15)),
              child: Center(child: Text(categories[index], style: TextStyle(fontWeight: FontWeight.w900, color: isActive ? Colors.white : AppTheme.primaryColor, fontSize: 13))),
            ),
          );
        },
      ),
    );
  }

  Widget _buildItemCard(InventoryItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)]),
      child: Row(
        children: [
          Container(width: 60, height: 60, decoration: BoxDecoration(color: const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(16)), child: Icon(item.icon, color: AppTheme.primaryColor)),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), Text('${item.volumeCft.toInt()} CFT | \$${item.basePrice.toInt()}', style: const TextStyle(color: Colors.grey, fontSize: 12))])),
          Row(children: [
            _qtyBtn(Icons.remove, () => setState(() { if (item.quantity > 0) item.quantity--; })),
            SizedBox(width: 40, child: Center(child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w900)))),
            _qtyBtn(Icons.add, () => setState(() => item.quantity++)),
          ]),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: AppTheme.primaryColor, size: 18)));

  Widget _buildLogisticsStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Move Logistics', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          _buildLocationField('Pickup Location', Icons.location_on_rounded, pickupLocation),
          const SizedBox(height: 16),
          _buildLocationField('Dropoff Location', Icons.flag_rounded, dropoffLocation),
          const SizedBox(height: 32),
          _buildFloorSelection(),
          const SizedBox(height: 32),
          _buildElevatorToggle(),
        ],
      ),
    );
  }

  Widget _buildElevatorToggle() => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(24)),
    child: Row(
      children: [
        const Icon(Icons.elevator_rounded, color: AppTheme.primaryColor),
        const SizedBox(width: 16),
        const Expanded(child: Text('Service Elevator Available?', style: TextStyle(fontWeight: FontWeight.w900))),
        Switch(value: hasElevator, onChanged: (v) => setState(() => hasElevator = v), activeColor: AppTheme.primaryColor),
      ],
    ),
  );

  Widget _buildLocationField(String label, IconData icon, String value) => Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(24)), child: Row(children: [Icon(icon, color: AppTheme.primaryColor), const SizedBox(width: 16), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)), Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15))])]));

  Widget _buildFloorSelection() => Row(children: [Expanded(child: _buildFloorCounter('Pickup Floor', pickupFloor, (v) => setState(() => pickupFloor = v))), const SizedBox(width: 16), Expanded(child: _buildFloorCounter('Dropoff Floor', dropoffFloor, (v) => setState(() => dropoffFloor = v)))]);

  Widget _buildFloorCounter(String label, int value, Function(int) onChange) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)), const SizedBox(height: 12), Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(16)), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [GestureDetector(onTap: () { if (value > 0) onChange(value - 1); }, child: const Icon(Icons.remove, size: 20)), Text('$value', style: const TextStyle(fontWeight: FontWeight.w900)), GestureDetector(onTap: () => onChange(value + 1), child: const Icon(Icons.add, size: 20))]))]);

  Widget _buildServicesStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Custom Services', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          _serviceTile('Packing', Icons.inventory_2_rounded, includePacking, (v) => setState(() => includePacking = v)),
          _serviceTile('Assembly', Icons.build_rounded, includeAssembly, (v) => setState(() => includeAssembly = v)),
          _serviceTile('Storage', Icons.warehouse_rounded, includeStorage, (v) => setState(() => includeStorage = v)),
        ],
      ),
    );
  }

  Widget _serviceTile(String title, IconData icon, bool val, Function(bool) onChange) => ListTile(leading: Icon(icon, color: AppTheme.primaryColor), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), trailing: Switch(value: val, onChanged: onChange, activeColor: AppTheme.primaryColor));

  Widget _buildQuoteSummaryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Final Move Quote', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          _costRow('Item Moving Cost', totalItemCost),
          _costRow('Packing Charges', totalPackingCost),
          _costRow('Labor & Professional Handling', laborCharges),
          const Divider(height: 32),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('TOTAL ESTIMATE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)), Text('\$${finalQuote.toInt()}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 24, color: AppTheme.primaryColor))]),
          const SizedBox(height: 32),
          _estimationCard('Truck Size', recommendedTruck, Icons.local_shipping_rounded),
        ],
      ),
    );
  }

  Widget _costRow(String label, double val) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(color: Colors.grey)), Text('\$${val.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold))]));

  Widget _estimationCard(String label, String value, IconData icon) => Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(24)), child: Row(children: [Icon(icon, color: AppTheme.primaryColor), const SizedBox(width: 16), Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)), Text(value, style: const TextStyle(fontWeight: FontWeight.w900))])]));

  // --- NEW STEP 5: SLOT SELECTION ---

  Widget _buildSlotSelectionStep() {
    final slots = ['08:00 AM', '10:30 AM', '01:00 PM', '03:30 PM', '06:00 PM'];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Date & Time', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF5F3FF), borderRadius: BorderRadius.circular(20)),
            child: Row(
              children: [
                const Icon(Icons.calendar_month_rounded, color: AppTheme.primaryColor),
                const SizedBox(width: 16),
                Text('${selectedDate.day}/${selectedDate.month}/${selectedDate.year}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Spacer(),
                TextButton(onPressed: () {}, child: const Text('Change')),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text('Available Slots', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: slots.map((slot) {
              final isSelected = selectedTimeSlot == slot;
              return GestureDetector(
                onTap: () => setState(() => selectedTimeSlot = slot),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isSelected ? AppTheme.primaryColor : Colors.grey.shade200),
                  ),
                  child: Text(slot, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // --- NEW STEP 6: PAYMENT ---

  Widget _buildPaymentStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Final Payment', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(24)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Amount', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Text('\$${finalQuote.toInt()}', style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                const Text('•••• •••• •••• 4582', style: TextStyle(color: Colors.white, fontSize: 18, letterSpacing: 2)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text('Select Payment Method', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _paymentTile('Credit / Debit Card', Icons.credit_card_rounded, true),
          _paymentTile('Digital Wallet', Icons.wallet_rounded, false),
          _paymentTile('Bank Transfer', Icons.account_balance_rounded, false),
        ],
      ),
    );
  }

  Widget _paymentTile(String title, IconData icon, bool isSelected) => ListTile(
    leading: Icon(icon, color: AppTheme.primaryColor),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    trailing: Radio(value: isSelected, groupValue: true, onChanged: (v) {}),
  );
}
