import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';

class SavedAddressesPage extends StatelessWidget {
  const SavedAddressesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Saved Addresses'),
        actions: [
          IconButton(icon: const Icon(Icons.add_location_alt_outlined, color: AppTheme.primaryColor), onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildAddressCard('Home', 'Marina Heights, Tower A, Apt 1402', true),
          const SizedBox(height: 16),
          _buildAddressCard('Office', 'Business Bay, Vision Tower, Floor 22', false),
          const SizedBox(height: 16),
          _buildAddressCard('Warehouse', 'Jebel Ali Free Zone, Unit 45', false),
          const SizedBox(height: 32),
          const Text('Recent Locations', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 16),
          _buildAddressCard('Other', 'Dubai Hills, Street 7, Villa 12', false, isRecent: true),
        ],
      ),
    );
  }

  Widget _buildAddressCard(String type, String address, bool isDefault, {bool isRecent = false}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isDefault ? AppTheme.primaryColor : Colors.transparent, width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.softCyan, borderRadius: BorderRadius.circular(16)),
            child: Icon(
              type == 'Home' ? Icons.home_rounded : (type == 'Office' ? Icons.business_rounded : Icons.location_on_rounded),
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(type, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    if (isDefault) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.primaryColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                        child: const Text('DEFAULT', style: TextStyle(color: AppTheme.primaryColor, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                Text(address, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.grey), onPressed: () {}),
        ],
      ),
    );
  }
}
