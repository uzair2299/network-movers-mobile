import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';

class NotificationItem {
  final String id;
  final String title;
  final String description;
  final String time;
  final String category; // 'move', 'promo', 'support'
  final IconData icon;
  final Color highlightColor;
  bool isUnread;
  final String? actionText;
  final String? actionRoute;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.category,
    required this.icon,
    required this.highlightColor,
    this.isUnread = true,
    this.actionText,
    this.actionRoute,
  });
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String _selectedCategory = 'All';

  // Stateful Notification mock database
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'Movers are on the way! 🚚',
      description: 'Driver Alex Carter in Toyota Dyna (NM-9824) has departed Karachi Clifton Hub. ETA is 10 mins.',
      time: 'Just Now',
      category: 'move',
      icon: Icons.local_shipping_rounded,
      highlightColor: const Color(0xFF3B82F6), // Vibrant Blue
      isUnread: true,
      actionText: 'Track Live Mover',
      actionRoute: 'track',
    ),
    NotificationItem(
      id: '2',
      title: 'Support Dispatch Update 🛡️',
      description: 'Sarah Desk replied: "I verified the elevator dimensions. We loaded 4 extra tie-down straps for safety."',
      time: '12 mins ago',
      category: 'support',
      icon: Icons.support_agent_rounded,
      highlightColor: const Color(0xFFF59E0B), // Amber Gold
      isUnread: true,
      actionText: 'Open Support Chat',
      actionRoute: '/chat',
    ),
    NotificationItem(
      id: '3',
      title: 'Weekend Relocation Discount! 🏷️',
      description: 'Save 20% on any upcoming storage or household move. Use code MOVESMART at booking checkout.',
      time: '2 hours ago',
      category: 'promo',
      icon: Icons.local_offer_rounded,
      highlightColor: const Color(0xFF10B981), // Emerald Green
      isUnread: true,
      actionText: 'Copy Promo Code',
      actionRoute: 'copy',
    ),
    NotificationItem(
      id: '4',
      title: 'Move Quote Approved ✅',
      description: 'Your premium Karachi residential moving estimate NM-9824 of \$1,340 has been verified and confirmed.',
      time: '1 day ago',
      category: 'move',
      icon: Icons.check_circle_rounded,
      highlightColor: const Color(0xFF3B82F6),
      isUnread: false,
    ),
    NotificationItem(
      id: '5',
      title: 'Gold Transit Insurance Secured 🛡️',
      description: 'All-risk insurance coverage up to \$50,000 has been activated for your active booking assets.',
      time: '1 day ago',
      category: 'support',
      icon: Icons.security_rounded,
      highlightColor: const Color(0xFF8B5CF6), // Purple
      isUnread: false,
    ),
    NotificationItem(
      id: '6',
      title: 'Referral Bonus Activated 🎁',
      description: 'Share your moving link with code UZAIR50. Friends get \$50 off and you get \$50 cash back!',
      time: '3 days ago',
      category: 'promo',
      icon: Icons.card_giftcard_rounded,
      highlightColor: const Color(0xFFE11D48), // Crimson Red
      isUnread: false,
    ),
  ];

  void _markAllAsRead() {
    setState(() {
      for (var n in _notifications) {
        n.isUnread = false;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All alerts marked as read.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _deleteNotification(String id) {
    setState(() {
      _notifications.removeWhere((element) => element.id == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notification removed.'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(milliseconds: 1500),
      ),
    );
  }

  void _handleAction(NotificationItem item) {
    if (item.actionRoute == '/chat') {
      Navigator.pushNamed(context, '/chat');
    } else if (item.actionRoute == 'copy') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Promo Code "MOVESMART" copied to clipboard! 🏷️'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } else if (item.actionRoute == 'track') {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF0E1428),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: const Color(0xFF3B82F6).withOpacity(0.3), width: 1.5),
          ),
          title: const Row(
            children: [
              Icon(Icons.radar_rounded, color: Color(0xFF3B82F6)),
              SizedBox(width: 10),
              Text('Live Radar Ping', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          content: const Text(
            'Alex Carter (Toyota Dyna Hino) is currently crossing Clifton Bridge. Moving speed: 45km/h. Live path tracking is initialized!',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Acknowledge', style: TextStyle(color: Color(0xFF60A5FA), fontWeight: FontWeight.bold)),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter logic
    final List<NotificationItem> filteredList = _notifications.where((n) {
      if (_selectedCategory == 'All') return true;
      if (_selectedCategory == 'Moves' && n.category == 'move') return true;
      if (_selectedCategory == 'Deals' && n.category == 'promo') return true;
      if (_selectedCategory == 'Support' && n.category == 'support') return true;
      return false;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF070B19),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // 1. Digital background connections art
            Positioned.fill(
              child: Image.asset(
                'assets/images/dashboard_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Drifting Royal Blue Plexus nodes
            Positioned.fill(
              child: PlexusBackgroundWidget(
                color: const Color(0xFF2563EB).withOpacity(0.35),
              ),
            ),

            // 3. Dark obsidian smoothing mask
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.85),
              ),
            ),

            // 4. Main Scroll Workspace Content
            SafeArea(
              child: Column(
                children: [
                  _buildHeaderAppBar(),
                  _buildCategoryFilterTabs(),
                  Expanded(
                    child: filteredList.isEmpty
                        ? _buildEmptyStateWidget()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            physics: const BouncingScrollPhysics(),
                            itemCount: filteredList.length,
                            itemBuilder: (context, index) {
                              final item = filteredList[index];
                              return _buildNotificationCard(item);
                            },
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

  Widget _buildHeaderAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          const Text(
            'NOTIFICATIONS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.0,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.done_all_rounded, color: Color(0xFF60A5FA)),
            onPressed: _markAllAsRead,
            tooltip: 'Mark All as Read',
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilterTabs() {
    final categories = ['All', 'Moves', 'Deals', 'Support'];
    return Container(
      height: 46,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isActive = _selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = cat),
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
                  cat == 'All' ? 'All Alerts 🔔' : (cat == 'Moves' ? 'Live Moves 🚚' : (cat == 'Deals' ? 'Deals & Promo 🏷️' : 'Support Desk 🛡️')),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isActive ? Colors.white : Colors.white.withOpacity(0.6),
                    fontSize: 11.5,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem item) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1428).withOpacity(item.isUnread ? 0.95 : 0.76),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: item.isUnread ? item.highlightColor.withOpacity(0.25) : Colors.white.withOpacity(0.06),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: item.isUnread ? item.highlightColor : Colors.white24,
                width: 5,
              ),
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon display
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: item.highlightColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item.icon, color: item.highlightColor, size: 20),
                  ),
                  const SizedBox(width: 14),

                  // Notification Title & details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14.5,
                                  color: item.isUnread ? Colors.white : Colors.white70,
                                ),
                              ),
                            ),
                            if (item.isUnread)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF3B82F6),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.description,
                          style: TextStyle(
                            color: item.isUnread ? Colors.white.withOpacity(0.65) : Colors.white.withOpacity(0.42),
                            fontSize: 12.5,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    item.time,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      if (item.actionText != null)
                        TextButton(
                          onPressed: () {
                            setState(() => item.isUnread = false);
                            _handleAction(item);
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            backgroundColor: item.highlightColor.withOpacity(0.12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: item.highlightColor.withOpacity(0.2), width: 1),
                            ),
                          ),
                          child: Text(
                            item.actionText!,
                            style: TextStyle(
                              color: item.highlightColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.white24),
                        onPressed: () => _deleteNotification(item.id),
                        constraints: const BoxConstraints(),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyStateWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.notifications_off_rounded, size: 54, color: Colors.white.withOpacity(0.3)),
          ),
          const SizedBox(height: 24),
          const Text(
            'All quiet in here!',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'No notifications match this category filter.',
            style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13),
          ),
        ],
      ),
    );
  }
}
