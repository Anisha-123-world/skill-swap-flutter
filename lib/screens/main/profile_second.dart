// File: lib/screens/Main/profile_second.dart
// INTEGRATED WITH AUTHSERVICE & OFFLINE DATABASE

import 'package:app/screens/Authentication/auth.dart';
import 'package:flutter/material.dart';
import 'dart:math';
import '/services/auth_service.dart';
import '/services/dbhelper.dart';
import '/screens/Authentication/login.dart';

class ProfileViewScreen extends StatefulWidget {
  const ProfileViewScreen({super.key});

  @override
  State<ProfileViewScreen> createState() => _ProfileViewScreenState();
}

class _ProfileViewScreenState extends State<ProfileViewScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;

  final AuthService _auth = AuthService();
  final DatabaseHelper _db = DatabaseHelper();

  List<String> teachSkills = [];
  List<String> learnSkills = [];
  bool isLoading = true;
  bool isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _bgController =
    AnimationController(duration: const Duration(seconds: 8), vsync: this)
      ..repeat();

    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      if (_auth.currentUser == null) {
        setState(() => isLoading = false);
        return;
      }

      final teach = await _auth.getUserTeachSkills(_auth.currentUser!.userId);
      final learn = await _auth.getUserLearnSkills(_auth.currentUser!.userId);

      setState(() {
        teachSkills = teach;
        learnSkills = learn;
        isLoading = false;
      });
      print('✅ User data loaded');
    } catch (e) {
      print('❌ Error loading user data: $e');
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _handleLogout();
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout() async {
    setState(() => isLoggingOut = true);

    await Future.delayed(const Duration(seconds: 1));
    await _auth.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const authScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Container(
      height: double.infinity,
      child: Stack(
        children: [
          _animatedCircle(
            top: -80,
            right: -60,
            size: 200,
            color: Colors.purpleAccent,
          ),
          _animatedCircle(
            bottom: -100,
            left: -80,
            size: 250,
            color: Colors.pinkAccent,
          ),
          SafeArea(
            child: isLoading
                ? const Center(
              child: CircularProgressIndicator(
                color: Colors.purpleAccent,
              ),
            )
                : user == null
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  const Text('Not logged in'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purpleAccent,
                    ),
                    child: const Text('Login'),
                  ),
                ],
              ),
            )
                : SingleChildScrollView(
              child: Column(
                children: [
                  _header(),
                  _profileInfo(user),
                  _stats(user),
                  _skillsSection(
                    'Skills I Can Teach',
                    teachSkills,
                    [Colors.purpleAccent, Colors.purple],
                  ),
                  _skillsSection(
                    'Skills I Want to Learn',
                    learnSkills,
                    [Colors.blue, Colors.blueAccent],
                  ),
                  _logoutButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Profile',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          IconButton(
            onPressed: () {
              // TODO: Edit profile
            },
            icon: const Icon(Icons.edit, color: Colors.purpleAccent),
          ),
        ],
      ),
    );
  }

  Widget _profileInfo(user) {
    return Column(
      children: [
        CircleAvatar(
          radius: 60,
          backgroundImage: user.profileImage != null
              ? NetworkImage(user.profileImage!)
              : null,
          child: user.profileImage == null
              ? const Icon(Icons.person, size: 60, color: Colors.grey)
              : null,
        ),
        const SizedBox(height: 16),
        Text(
          user.name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user.email,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 8),
        if (user.bio != null && user.bio!.isNotEmpty)
          Text(
            user.bio!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          ),
      ],
    );
  }

  Widget _stats(user) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: _statCard(
              '${user.swapsCompleted}',
              'Swaps',
              Colors.purpleAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              '${user.rating}',
              'Rating',
              Colors.pinkAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _statCard(
              '0',
              'Reviews',
              Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _skillsSection(
      String title,
      List<String> skills,
      List<Color> colors,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          skills.isEmpty
              ? Text(
            'No skills added yet',
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 14,
            ),
          )
              : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: skills.map<Widget>((skill) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: colors),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  skill,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _logoutButton() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          onPressed: isLoggingOut ? null : _showLogoutConfirmation,

          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isLoggingOut
              ? const CircularProgressIndicator(color: Colors.white)
              : const Text(
            'Logout',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _statCard(String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withOpacity(0.1),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _animatedCircle({
    double? top,
    double? left,
    double? right,
    double? bottom,
    required double size,
    required Color color,
  }) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: AnimatedBuilder(
        animation: _bgController,
        builder: (_, __) => Transform.translate(
          offset: Offset(
            40 * sin(_bgController.value * 2 * pi),
            60 * cos(_bgController.value * 2 * pi),
          ),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withOpacity(0.25),
                  color.withOpacity(0.05),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}