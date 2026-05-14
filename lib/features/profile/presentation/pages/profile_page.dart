import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildProfileHeader(context),
            _buildLoyaltyCard(),
            _buildSection([
              _buildMenuItem(context, Icons.person_outline_rounded, 'Personal Information', 'Name, Email, Phone', '/personal-info'),
              _buildMenuItem(context, Icons.location_on_outlined, 'Saved Addresses', 'Home, Office, Other', '/saved-addresses'),
            ]),
            _buildSection([
              _buildMenuItem(context, Icons.assignment_outlined, 'My Bookings', 'Upcoming, Active, Completed', '/bookings-history'),
              _buildMenuItem(context, Icons.map_outlined, 'Live Tracking', 'Real-time move updates', null),
            ]),
            _buildSection([
              _buildMenuItem(context, Icons.credit_card_outlined, 'Payment Methods', 'Cards, Wallets, Billing', null),
              _buildMenuItem(context, Icons.notifications_none_rounded, 'Notifications', 'Alerts, Preferences', null),
            ]),
            _buildSection([
              _buildMenuItem(context, Icons.security_outlined, 'Security Settings', 'Password, 2FA, Sessions', null),
              _buildMenuItem(context, Icons.help_outline_rounded, 'Support & Help', 'Chat, Call, Tickets', null),
            ]),
            _buildSection([
              _buildMenuItem(context, Icons.star_outline_rounded, 'Ratings & Reviews', 'Crew feedback, History', null),
              _buildMenuItem(context, Icons.verified_user_outlined, 'Insurance & Claims', 'Policies, Active claims', null),
            ]),
            _buildSection([
              _buildMenuItem(context, Icons.warehouse_outlined, 'Storage Management', 'Stored items, Units', null),
              _buildMenuItem(context, Icons.business_outlined, 'Corporate Profile', 'Business relocations', null),
            ]),
            const SizedBox(height: 40),
            _buildLogoutButton(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2), width: 2),
            ),
            child: const CircleAvatar(
              radius: 40,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=johny'),
            ),
          ),
          const SizedBox(width: 20),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Johny Moving',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.textPrimary),
                ),
                Text(
                  '+971 50 123 4567',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryColor),
            onPressed: () => Navigator.pushNamed(context, '/personal-info'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoyaltyCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: AppTheme.primaryColor.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10)),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Silver Member', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('2,095 Points', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white24,
              elevation: 0,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Redeem'),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, String subtitle, String? route) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: AppTheme.softCyan, borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: AppTheme.primaryColor, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      onTap: () {
        if (route != null) {
          Navigator.pushNamed(context, route);
        }
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TextButton(
        onPressed: () {
          // Logout Flow: Clear stack and go to Splash
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
        },
        style: TextButton.styleFrom(
          foregroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(vertical: 16),
          minimumSize: const Size(double.infinity, 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0x33FF0000))),
        ),
        child: const Text('Logout Account', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }
}
