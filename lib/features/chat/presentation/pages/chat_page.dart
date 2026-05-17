import 'dart:async';
import 'package:flutter/material.dart';
import 'package:network_mover/app/app_theme.dart';
import 'package:network_mover/features/auth/presentation/widgets/plexus_background.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  // Navigation State: null means we are in the Inbox list, otherwise we are chatting with a specific contact.
  Map<String, dynamic>? _activeContact;

  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  // Simulated Inbox Contacts
  final List<Map<String, dynamic>> _contacts = [
    {
      'name': 'Alex Carter 🚚',
      'role': 'Active Mover & Driver',
      'online': true,
      'unread': 2,
      'avatar': 'A',
      'avatarColor': const Color(0xFF10B981),
      'vehicle': 'Toyota Dyna Hino • Karachi Central',
      'messages': [
        {'text': 'Hello Uzair, this is Alex Carter. I am your assigned mover for booking #NM-9824.', 'isMe': false, 'time': '10:15 AM'},
        {'text': 'I have prepared the Hino truck and will be arriving at your Clifton pickup address shortly. Let me know if you have any special instructions!', 'isMe': false, 'time': '10:16 AM'},
        {'text': 'Thanks Alex, please bring extra padding for the glass table.', 'isMe': true, 'time': '10:20 AM'},
        {'text': 'Absolutely, got the bubble wraps and blankets ready! 👍', 'isMe': false, 'time': '10:21 AM'},
      ]
    },
    {
      'name': 'Sarah Desk 🛡️',
      'role': 'Customer Support Specialist',
      'online': true,
      'unread': 0,
      'avatar': 'S',
      'avatarColor': const Color(0xFF3B82F6),
      'vehicle': 'Support Center HQ',
      'messages': [
        {'text': 'Hi Uzair, thank you for reaching out to Network Movers Support. How can I assist you with your booking today?', 'isMe': false, 'time': '09:00 AM'},
      ]
    },
    {
      'name': 'Logistics Hub 🏢',
      'role': 'HQ Coordinator',
      'online': false,
      'unread': 0,
      'avatar': 'H',
      'avatarColor': const Color(0xFF8B5CF6),
      'vehicle': 'Main Dispatch Office',
      'messages': [
        {'text': 'Your booking #NM-9824 has been successfully approved and coordinated.', 'isMe': false, 'time': 'Yesterday'},
      ]
    }
  ];

  bool _isTyping = false;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // Simulate smart logistics reply from driver/agent
  void _simulateReply(String userMessage) {
    setState(() {
      _isTyping = true;
    });
    _scrollToBottom();

    // 2 seconds typing simulation
    Timer(const Duration(milliseconds: 2000), () {
      if (!mounted || _activeContact == null) return;

      String replyText = '';
      final msgLower = userMessage.toLowerCase();

      if (_activeContact!['name'].contains('Alex')) {
        // Driver specific automated context replies
        if (msgLower.contains('where') || msgLower.contains('location') || msgLower.contains('near')) {
          replyText = 'Stuck in light traffic near DHA Phase 6. Estimated ETA is 10 mins! 📍';
        } else if (msgLower.contains('hi') || msgLower.contains('hello') || msgLower.contains('hey')) {
          replyText = 'Hello Uzair! I am packing the final items in the truck now. On my way shortly! 🚚';
        } else if (msgLower.contains('okay') || msgLower.contains('ok') || msgLower.contains('cool')) {
          replyText = 'Perfect, see you soon! Let me know if anything else pops up.';
        } else {
          replyText = 'Got it, Uzair! Assisting with your move details. Let me know if you need anything else! 👍';
        }
      } else if (_activeContact!['name'].contains('Sarah')) {
        // Support specialist replies
        if (msgLower.contains('refund') || msgLower.contains('cancel')) {
          replyText = 'I can definitely look into our refund policies for you. Let me check the details of booking #NM-9824 right away.';
        } else if (msgLower.contains('price') || msgLower.contains('quote') || msgLower.contains('cost')) {
          replyText = 'Our price quotes are dynamically computed based on move size and distance. Would you like me to review your invoice detail?';
        } else {
          replyText = 'I am checking that details for you right now. Please give me one moment! 🛡️';
        }
      } else {
        replyText = 'Your request has been logged at Dispatch HQ. We are coordinating active movers.';
      }

      setState(() {
        _isTyping = false;
        // Append response to the current active contact message array
        _activeContact!['messages'].add({
          'text': replyText,
          'isMe': false,
          'time': 'Just now',
        });
      });
      _scrollToBottom();
    });
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();

    setState(() {
      _activeContact!['messages'].add({
        'text': text,
        'isMe': true,
        'time': 'Just now',
      });
    });

    _scrollToBottom();
    _simulateReply(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF070B19), // Unified deep space theme
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            // 1. Tech connection background artwork
            Positioned.fill(
              child: Image.asset(
                'assets/images/dashboard_bg.jpg',
                fit: BoxFit.cover,
              ),
            ),

            // 2. Subtle procedural blue plexus network
            Positioned.fill(
              child: PlexusBackgroundWidget(
                color: const Color(0xFF2563EB).withOpacity(0.3),
              ),
            ),

            // 3. Deep obsidian smoothing overlay
            Positioned.fill(
              child: Container(
                color: const Color(0xFF070B19).withOpacity(0.82),
              ),
            ),

            // Main Content Area
            SafeArea(
              child: _activeContact == null ? _buildInboxView() : _buildChatConversationView(),
            ),
          ],
        ),
      ),
    );
  }

  // Visual Inbox / Active Threads view
  Widget _buildInboxView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'NETWORK MOVERS COMMUNICATIONS',
                    style: TextStyle(
                      color: Color(0xFF3B82F6),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Active Conversations',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Search support threads
          TextField(
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Search conversations or help hubs...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
              prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF3B82F6)),
              filled: true,
              fillColor: const Color(0xFF0E1428).withOpacity(0.8),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Active Threads List
          Expanded(
            child: ListView.builder(
              itemCount: _contacts.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final contact = _contacts[index];
                final messages = contact['messages'] as List<Map<String, dynamic>>;
                final lastMsg = messages.isNotEmpty ? messages.last['text'] ?? '' : '';
                final lastTime = messages.isNotEmpty ? messages.last['time'] ?? '' : '';
                final isOnline = contact['online'] as bool;
                final avatarColor = contact['avatarColor'] as Color;

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E1428).withOpacity(0.85),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white.withOpacity(0.1), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: avatarColor.withOpacity(0.2),
                          child: Text(
                            contact['avatar'] as String,
                            style: TextStyle(color: avatarColor, fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (isOnline)
                          Positioned(
                            right: 1,
                            bottom: 1,
                            child: Container(
                              width: 13,
                              height: 13,
                              decoration: BoxDecoration(
                                color: const Color(0xFF10B981),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF0E1428), width: 2),
                              ),
                            ),
                          ),
                      ],
                    ),
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            contact['name'] as String,
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                          ),
                        ),
                        Text(
                          lastTime,
                          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 11),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            contact['role'] as String,
                            style: const TextStyle(color: Color(0xFF93C5FD), fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lastMsg,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    trailing: contact['unread'] > 0
                        ? Container(
                            padding: const EdgeInsets.all(7.5),
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              contact['unread'].toString(),
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
                            ),
                          )
                        : const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 14),
                    onTap: () {
                      setState(() {
                        contact['unread'] = 0; // Clear unreads
                        _activeContact = contact;
                      });
                      _scrollToBottom();
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // High-Fidelity Active Chat Conversation Screen
  Widget _buildChatConversationView() {
    final messages = _activeContact!['messages'] as List<Map<String, dynamic>>;
    final isOnline = _activeContact!['online'] as bool;
    final avatarColor = _activeContact!['avatarColor'] as Color;

    return Column(
      children: [
        // Custom Glassmorphic App Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1428).withOpacity(0.9),
            border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2)),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                onPressed: () {
                  setState(() {
                    _activeContact = null;
                  });
                },
              ),
              const SizedBox(width: 4),

              // Avatar with Online indicator
              Stack(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: avatarColor.withOpacity(0.2),
                    child: Text(
                      _activeContact!['avatar'] as String,
                      style: TextStyle(color: avatarColor, fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 11,
                        height: 11,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF0E1428), width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 14),

              // Active Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _activeContact!['name'] as String,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _activeContact!['vehicle'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 11),
                    ),
                  ],
                ),
              ),

              // Action calls
              IconButton(
                icon: const Icon(Icons.phone_outlined, color: Color(0xFF3B82F6)),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Simulating call to ${_activeContact!['name'].split(' ')[0]}...'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // Message bubbles timeline area
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            itemCount: messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (context, index) {
              // If last item and currently typing simulation state active, draw typing indicator bubble
              if (index == messages.length) {
                return _buildTypingIndicatorBubble();
              }

              final msg = messages[index];
              final isMe = msg['isMe'] == 'true' || msg['isMe'] == true;
              final time = msg['time'] ?? 'Just now';

              return Align(
                alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.76),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isMe
                        ? const Color(0xFF2563EB).withOpacity(0.85) // Me: Glowing Tech Blue Bubble
                        : const Color(0xFF1E293B).withOpacity(0.85), // Them: Sleek Dark Slate Bubble
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: isMe ? const Radius.circular(20) : Radius.zero,
                      bottomRight: isMe ? Radius.zero : const Radius.circular(20),
                    ),
                    border: Border.all(
                      color: isMe ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.06),
                      width: 1.2,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        msg['text'] ?? '',
                        style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.3),
                      ),
                      const SizedBox(height: 5),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: Text(
                          time,
                          style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 9.5),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),

        // Message typing bottom bar input
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF0E1428).withOpacity(0.9),
            border: Border(top: BorderSide(color: Colors.white.withOpacity(0.08))),
          ),
          child: Row(
            children: [
              // Attachment action (simulated)
              Container(
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF181F38),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: IconButton(
                  icon: const Icon(Icons.add_photo_alternate_outlined, color: Color(0xFF93C5FD), size: 20),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Simulated sharing media or location...'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ),

              // Message Input
              Expanded(
                child: TextField(
                  controller: _textController,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: InputDecoration(
                    hintText: 'Type your message...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.36), fontSize: 14),
                    filled: true,
                    fillColor: const Color(0xFF181F38),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide(color: Colors.white.withOpacity(0.08), width: 1.2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: Color(0xFF3B82F6), width: 1.5),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Send button
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF2563EB),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Typing indicator dots widget bubble
  Widget _buildTypingIndicatorBubble() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B).withOpacity(0.85),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          border: Border.all(color: Colors.white.withOpacity(0.06), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_activeContact!['name'].split(' ')[0]} is typing',
              style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
