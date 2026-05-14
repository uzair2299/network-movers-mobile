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
  final int _totalSteps = 4;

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
  double get distanceCharges => 500; // Base distance charge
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
      actions: [
        if (totalVolume > 0)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 20),
              child: Text('${totalVolume.toInt()} CFT', style: const TextStyle(color: AppTheme.primaryColor, fontWeight: FontWeight.w900)),
            ),
          ),
      ],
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
                boxShadow: isActive ? [BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 10)] : null,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBottomAction() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -10))],
      ),
      child: Row(
        children: [
          if (_currentStep == 3) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('ESTIMATED QUOTE', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                Text('\$${finalQuote.toInt()}', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.w900)),
              ],
            ),
            const SizedBox(width: 24),
          ],
          Expanded(
            child: AppButton(
              text: _currentStep == 3 ? 'Confirm Booking' : 'Continue to Next Step',
              onPressed: _nextStep,
            ),
          ),
        ],
      ),
    );
  }

  // --- STEP 1: INVENTORY SELECTION ---

  Widget _buildInventoryStep() {
    final categories = ['Bedroom', 'Living Room', 'Electronics', 'Boxes'];
    final filteredItems = items.where((item) => item.category == selectedCategory).toList();

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(24, 20, 24, 10),
          child: Text('Select Household Items', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.textPrimary)),
        ),
        _buildCategoryTabs(categories),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: filteredItems.length,
            itemBuilder: (context, index) {
              final item = filteredItems[index];
              return _buildItemCard(item);
            },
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
          final cat = categories[index];
          final isActive = selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.primaryColor : AppTheme.softCyan,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(fontWeight: FontWeight.w900, color: isActive ? Colors.white : AppTheme.primaryColor, fontSize: 13),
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
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
        border: Border.all(color: item.quantity > 0 ? AppTheme.primaryColor.withOpacity(0.3) : Colors.transparent),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(color: AppTheme.softPurple, borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.inventory_2_rounded, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                Text('${item.volumeCft.toInt()} CFT | \$${item.basePrice.toInt()}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          _buildQuantitySelector(item),
        ],
      ),
    );
  }

  Widget _buildQuantitySelector(InventoryItem item) {
    return Row(
      children: [
        _qtyBtn(Icons.remove, () => setState(() { if (item.quantity > 0) item.quantity--; })),
        SizedBox(width: 40, child: Center(child: Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w900)))),
        _qtyBtn(Icons.add, () => setState(() => item.quantity++)),
      ],
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(color: AppTheme.softCyan, borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: AppTheme.primaryColor, size: 18),
      ),
    );
  }

  // --- STEP 2: LOGISTICS ---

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

  Widget _buildLocationField(String label, IconData icon, String value) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.softCyan, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFloorSelection() {
    return Row(
      children: [
        Expanded(child: _buildFloorCounter('Pickup Floor', pickupFloor, (v) => setState(() => pickupFloor = v))),
        const SizedBox(width: 16),
        Expanded(child: _buildFloorCounter('Dropoff Floor', dropoffFloor, (v) => setState(() => dropoffFloor = v))),
      ],
    );
  }

  Widget _buildFloorCounter(String label, int value, Function(int) onChange) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(16)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(onTap: () { if (value > 0) onChange(value - 1); }, child: const Icon(Icons.remove, size: 20)),
              Text('$value', style: const TextStyle(fontWeight: FontWeight.w900)),
              GestureDetector(onTap: () => onChange(value + 1), child: const Icon(Icons.add, size: 20)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildElevatorToggle() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.softPurple, borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          const Icon(Icons.elevator_rounded, color: AppTheme.primaryColor),
          const SizedBox(width: 16),
          const Expanded(child: Text('Service Elevator Available?', style: TextStyle(fontWeight: FontWeight.w900))),
          Switch(value: hasElevator, onChanged: (v) => setState(() => hasElevator = v), activeColor: AppTheme.primaryColor),
        ],
      ),
    );
  }

  // --- STEP 3: SERVICES ---

  Widget _buildServicesStep() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Custom Services', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          _buildServiceTile('Premium Packing', 'Full protection for all items', Icons.inventory_2_rounded, includePacking, (v) => setState(() => includePacking = v)),
          _buildServiceTile('Furniture Assembly', 'Expert dismantling & setup', Icons.build_rounded, includeAssembly, (v) => setState(() => includeAssembly = v)),
          _buildServiceTile('Short-term Storage', 'Safe storage for up to 30 days', Icons.warehouse_rounded, includeStorage, (v) => setState(() => includeStorage = v)),
        ],
      ),
    );
  }

  Widget _buildServiceTile(String title, String desc, IconData icon, bool val, Function(bool) onChange) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: val ? AppTheme.softCyan : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: val ? AppTheme.primaryColor : Colors.grey.shade100),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, color: AppTheme.primaryColor, size: 30),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        subtitle: Text(desc, style: const TextStyle(fontSize: 12)),
        trailing: Checkbox(value: val, onChanged: (v) => onChange(v!), activeColor: AppTheme.primaryColor),
        onTap: () => onChange(!val),
      ),
    );
  }

  // --- STEP 4: QUOTE SUMMARY ---

  Widget _buildQuoteSummaryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Final Move Quote', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 24),
          _buildLogisticsSummary(),
          const SizedBox(height: 24),
          _buildCostBreakdown(),
          const SizedBox(height: 24),
          _buildResourceEstimation(),
        ],
      ),
    );
  }

  Widget _buildLogisticsSummary() {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      opacity: 0.05,
      child: Column(
        children: [
          _summaryRow(Icons.location_on_rounded, 'Pickup', pickupLocation),
          const SizedBox(height: 12),
          _summaryRow(Icons.flag_rounded, 'Dropoff', dropoffLocation),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoPill(Icons.calendar_month_rounded, 'May 24th'),
              _infoPill(Icons.elevator_rounded, hasElevator ? 'Elevator' : 'No Elevator'),
              _infoPill(Icons.layers_rounded, 'Floors: $pickupFloor-$dropoffFloor'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ],
    );
  }

  Widget _infoPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Icon(icon, size: 14, color: AppTheme.primaryColor),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCostBreakdown() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppTheme.softPurple, borderRadius: BorderRadius.circular(32)),
      child: Column(
        children: [
          _costRow('Item Moving Cost', totalItemCost),
          _costRow('Packing Charges', totalPackingCost),
          _costRow('Labor & Professional Handling', laborCharges),
          _costRow('Distance & Logistics', distanceCharges),
          if (floorCharges > 0) _costRow('Manual Carry (Floor Charges)', floorCharges),
          const Divider(height: 32, color: Colors.white30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('TOTAL ESTIMATE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              Text('\$${finalQuote.toInt()}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22, color: AppTheme.primaryColor)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _costRow(String label, double val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
          Text('\$${val.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildResourceEstimation() {
    return Row(
      children: [
        Expanded(
          child: _estimationCard('Recommended Truck', recommendedTruck, Icons.local_shipping_rounded),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _estimationCard('Recommended Crew', '$recommendedCrew Professional Movers', Icons.people_rounded),
        ),
      ],
    );
  }

  Widget _estimationCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.softCyan, borderRadius: BorderRadius.circular(24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(height: 12),
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
        ],
      ),
    );
  }
}
