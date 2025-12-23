// File: lib/screens/Main/discover.dart
// FINAL - FULLY INTEGRATED WITH OFFLINE DATABASE

import 'package:flutter/material.dart';
import 'dart:math';
import 'package:uuid/uuid.dart';
import '/models/database_model.dart';
import '/services/dbhelper.dart';
import '/services/auth_service.dart';
import '/screens/main/profile_second.dart';
import '/screens/main/request.dart';
import 'chat.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late List<Widget> _pages;

  final DatabaseHelper _db = DatabaseHelper();
  final AuthService _auth = AuthService();

  List<DiscoverUserModel> discoverUsers = [];
  bool isDiscoverLoading = true;

  @override
  void initState() {
    super.initState();
    _pages = [
      _buildDiscoverHome(),
      const RequestsScreen(),
      const ChatScreen(),
      const ProfileViewScreen(),
    ];

    _loadDiscoverUsers();
  }

  Future<void> _loadDiscoverUsers() async {
    try {
      final users = await _db.getDiscoverUsers();
      setState(() {
        discoverUsers = users;
        isDiscoverLoading = false;
      });
      print('✅ Loaded ${users.length} discover users');
    } catch (e) {
      print('❌ Error loading users: $e');
      setState(() => isDiscoverLoading = false);
    }
  }

  Future<void> _addSampleDiscoverUsers() async {
    try {
      await _db.clearDiscoverCache();

      final sampleUsers = [
        DiscoverUserModel(
          userId: 'user1',
          name: 'Alex Chen',
          image: 'https://via.placeholder.com/100',
          status: 'Available for skill swap',
          canTeach: ['Python', 'Data Science', 'Math'],
          wantsToLearn: ['UI/UX', 'Guitar', 'Spanish'],
          badge: 'Perfect Match',
          addedAt: DateTime.now(),
        ),
        DiscoverUserModel(
          userId: 'user2',
          name: 'Sam Rivera',
          image: 'https://via.placeholder.com/100',
          status: 'Available for skill swap',
          canTeach: ['Guitar', 'Piano'],
          wantsToLearn: ['Python', 'Web Design'],
          badge: 'Great Match',
          addedAt: DateTime.now(),
        ),
        DiscoverUserModel(
          userId: 'user3',
          name: 'Jordan Smith',
          image: 'https://via.placeholder.com/100',
          status: 'Available for skill swap',
          canTeach: ['Photography', 'Video Editing'],
          wantsToLearn: ['Coding', 'Design'],
          badge: 'Good Match',
          addedAt: DateTime.now(),
        ),
        DiscoverUserModel(
          userId: 'user4',
          name: 'Emma Wilson',
          image: 'https://via.placeholder.com/100',
          status: 'Available for skill swap',
          canTeach: ['Graphic Design', 'UI/UX'],
          wantsToLearn: ['JavaScript', 'React'],
          badge: 'Perfect Match',
          addedAt: DateTime.now(),
        ),
        DiscoverUserModel(
          userId: 'user5',
          name: 'Marcus Johnson',
          image: 'https://via.placeholder.com/100',
          status: 'Available for skill swap',
          canTeach: ['Music Theory', 'Piano'],
          wantsToLearn: ['Photography', 'Video'],
          badge: 'Great Match',
          addedAt: DateTime.now(),
        ),
      ];

      for (var user in sampleUsers) {
        await _db.insertDiscoverUser(user);
      }

      _loadDiscoverUsers();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Sample users loaded')),
        );
      }
      print('✅ Sample discover users added');
    } catch (e) {
      print('❌ Error adding sample users: $e');
    }
  }

  Future<void> _sendRequest(DiscoverUserModel user) async {
    try {
      if (_auth.currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please login first')),
        );
        return;
      }

      final request = RequestModel(
        requestId: const Uuid().v4(),
        fromUserId: _auth.currentUser!.userId,
        fromUserName: _auth.currentUser!.name,
        fromUserImage: _auth.currentUser!.profileImage,
        toUserId: user.userId,
        toUserName: user.name,
        canTeach: user.canTeach,
        wantsToLearn: user.wantsToLearn,
        status: 'pending',
        createdAt: DateTime.now(),
      );

      await _db.insertRequest(request);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('📨 Request sent to ${user.name}')),
        );

        // Navigate to requests tab
        setState(() => _currentIndex = 1);
      }

      print('✅ Request sent to ${user.name}');
    } catch (e) {
      print('❌ Error sending request: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.purpleAccent,
        unselectedItemColor: Colors.grey,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Discover'),
          BottomNavigationBarItem(icon: Icon(Icons.mail_outline), label: 'Requests'),
          BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildDiscoverHome() {
    AnimationController bgController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    return Stack(
      children: [
        _buildAnimatedCircles(bgController),
        SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildDiscoverButton(),
              const SizedBox(height: 16),

              // Loading
              if (isDiscoverLoading)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Colors.purpleAccent,
                    ),
                  ),
                ),

              // Empty State
              if (!isDiscoverLoading && discoverUsers.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No users found',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _addSampleDiscoverUsers,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purpleAccent,
                          ),
                          child: const Text('Load Sample Users'),
                        ),
                      ],
                    ),
                  ),
                ),

              // Users List
              if (!isDiscoverLoading && discoverUsers.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    itemCount: discoverUsers.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: _buildUserCard(discoverUsers[index]),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Colors.purpleAccent, Colors.pinkAccent],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              const Text(
                'SkillSwap',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.search, color: Colors.grey),
                splashRadius: 24,
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.tune, color: Colors.grey),
                splashRadius: 24,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDiscoverButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: () {
            _loadDiscoverUsers();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purpleAccent,
            elevation: 4,
            shadowColor: Colors.purpleAccent.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: const Text(
            'Discover',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCircles(AnimationController controller) {
    return Stack(
      children: [
        Positioned(
          top: -80,
          right: -60,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                40 * sin(controller.value * 2 * pi),
                60 * cos(controller.value * 2 * pi),
              ),
              child: _circle(Colors.purpleAccent, 200),
            ),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -80,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) => Transform.translate(
              offset: Offset(
                50 * cos(controller.value * 2 * pi),
                70 * sin(controller.value * 2 * pi),
              ),
              child: _circle(Colors.pinkAccent, 250),
            ),
          ),
        ),
      ],
    );
  }

  Widget _circle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
        ),
      ),
    );
  }

  Widget _buildUserCard(DiscoverUserModel user) {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      shadowColor: Colors.black.withOpacity(0.12),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber.shade50, Colors.orange.shade50.withOpacity(0.5)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.shade400, Colors.orange.shade600],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.orange.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Text(
                  user.badge ?? 'Match',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // User Info
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundImage: user.image != null
                        ? NetworkImage(user.image!)
                        : null,
                    child: user.image == null
                        ? const Icon(Icons.person)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.status ?? 'Available',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Skills Can Teach
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Can teach:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: user.canTeach.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.purpleAccent, Colors.purple],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          skill,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Skills Want to Learn
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wants to learn:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: user.wantsToLearn.map((skill) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.blue, Colors.blueAccent],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          skill,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 10,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Send Request Button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    _sendRequest(user);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purpleAccent,
                    elevation: 3,
                    shadowColor: Colors.purpleAccent.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.send, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Send Request',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}