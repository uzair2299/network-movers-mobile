import 'package:flutter/material.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';
import 'package:network_mover/features/auth/data/datasource/auth_local_datasource.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _localDataSource = AuthLocalDataSource();
  String _fullName = '';
  String _initials = '';
  String _phoneNumber = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await _localDataSource.getUser();
    if (user != null && mounted) {
      setState(() {
        _fullName = '${user.firstName} ${user.lastName}'.trim();
        if (_fullName.isEmpty) {
          _fullName = user.username;
        }
        
        final firstChar = user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : '';
        final lastChar = user.lastName.isNotEmpty ? user.lastName[0].toUpperCase() : '';
        _initials = '$firstChar$lastChar';
        if (_initials.isEmpty && user.username.isNotEmpty) {
          _initials = user.username[0].toUpperCase();
        }

        _phoneNumber = user.phoneNumber;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19), // Deep spaces black
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // 1. Digital artwork background
            Positioned.fill(
              child: Image.asset(
                'assets/images/dashboard_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Procedural blue plexus animation
            Positioned.fill(
              child: PlexusBackgroundWidget(
                color: const Color(0xFF2563EB).withOpacity(0.3),
              ),
            ),

            // 3. Translucent obsidian smoothing layer
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.85),
              ),
            ),

            // 4. Main Profile Elements Scrollable Area
            SafeArea(
              child: Column(
                children: [
                  // App Bar Header
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'MY PROFILE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.0,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.settings_outlined, color: Colors.white),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Settings panel simulation...'), behavior: SnackBarBehavior.floating),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          _buildProfileHeader(context),
                          _buildLoyaltyCard(context),
                          
                          _buildSection([
                            _buildMenuItem(context, Icons.person_outline_rounded, 'Personal Information', '${_fullName.isNotEmpty ? _fullName : 'Guest'}, Name, Email, Phone', '/personal-info'),
                            _buildMenuItem(context, Icons.location_on_outlined, 'Saved Addresses', 'Home DHA, Clifton Office', '/saved-addresses'),
                          ]),

                          _buildSection([
                            _buildMenuItem(context, Icons.assignment_outlined, 'My Bookings', 'Upcoming, Active, Completed', '/bookings-history'),
                            _buildMenuItem(context, Icons.map_outlined, 'Live Tracking Selector', 'Real-time active move updates', null),
                          ]),

                          _buildSection([
                            _buildMenuItem(context, Icons.credit_card_outlined, 'Payment Methods', 'Cards, Wallets, Billing', null),
                            _buildMenuItem(context, Icons.notifications_none_rounded, 'Notifications Preferences', 'Alerts, sound profiles', null),
                          ]),

                          _buildSection([
                            _buildMenuItem(context, Icons.security_outlined, 'Security Settings', 'Password, 2FA, Sessions', null),
                            _buildMenuItem(context, Icons.help_outline_rounded, 'Support & Help Desk', 'Interactive live assistant chat', '/chat'),
                          ]),

                          _buildSection([
                            _buildMenuItem(context, Icons.star_outline_rounded, 'Ratings & Reviews', 'Crew feedback, History', null),
                            _buildMenuItem(context, Icons.verified_user_outlined, 'Insurance & Claims Protection', 'Policies, active claims status', null),
                          ]),

                          _buildSection([
                            _buildMenuItem(context, Icons.warehouse_outlined, 'Storage Management Units', 'Stored items inventory log', null),
                            _buildMenuItem(context, Icons.business_outlined, 'Corporate Profile Panel', 'Business relocation setups', null),
                          ]),

                          const SizedBox(height: 32),
                          _buildLogoutButton(context),
                          const SizedBox(height: 48),
                        ],
                      ),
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

  Widget _buildProfileHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          // Elegant customized initials avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF2563EB), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withOpacity(0.2),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 38,
              backgroundColor: const Color(0xFF0E1428),
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF60A5FA), Color(0xFF2563EB)],
                ).createShader(bounds),
                child: Text(
                  _initials.isNotEmpty ? _initials : 'G',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _fullName.isNotEmpty ? _fullName : 'Guest User',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(width: 6),
                    const Text('👋', style: TextStyle(fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  _phoneNumber.isNotEmpty ? _phoneNumber : 'No phone number',
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Color(0xFF3B82F6)),
            onPressed: () => Navigator.pushNamed(context, '/personal-info'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoyaltyCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1E293B).withOpacity(0.85),
            const Color(0xFF0F172A).withOpacity(0.85),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.stars_rounded, color: Color(0xFFF59E0B), size: 16),
                    SizedBox(width: 6),
                    Text(
                      'Platinum Tier Member 👑',
                      style: TextStyle(color: Color(0xFF93C5FD), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.white, Color(0xFF93C5FD)],
                  ).createShader(bounds),
                  child: const Text(
                    '4,850 Premium Points',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Points redemption screen simulation...'), behavior: SnackBarBehavior.floating),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB).withOpacity(0.2),
              elevation: 0,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: const Color(0xFF2563EB).withOpacity(0.4), width: 1.2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text('Redeem', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(0.85), // Glassmorphic obsidian container
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, String subtitle, String? route) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      leading: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: const Color(0xFF2563EB).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2563EB).withOpacity(0.22), width: 1.2),
        ),
        child: Icon(icon, color: const Color(0xFF60A5FA), size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.white),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2.0),
        child: Text(
          subtitle,
          style: TextStyle(color: Colors.white.withOpacity(0.42), fontSize: 11.5),
        ),
      ),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.white24),
      onTap: () {
        if (route != null) {
          Navigator.pushNamed(context, route);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Opening $title simulation panel...'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: const Color(0xFF2563EB),
            ),
          );
        }
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: InkWell(
        onTap: () async {
          await _localDataSource.clearToken();
          await _localDataSource.clearUser();
          if (!context.mounted) return;
          // Logout Flow: Clear stack and go to Splash welcome screen
          Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Logged out of ${_fullName.isNotEmpty ? _fullName : 'user'}\'s session. Splash network loaded.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444).withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3), width: 1.5),
          ),
          child: const Center(
            child: Text(
              'Logout Account',
              style: TextStyle(color: Color(0xFFFCA5A5), fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5),
            ),
          ),
        ),
      ),
    );
  }
}
