// File: lib/screens/Auth/profile_setup.dart
// INTEGRATED WITH AUTHSERVICE & OFFLINE DATABASE

import 'package:flutter/material.dart';
import 'dart:math';
import '/services/auth_service.dart';
import '/screens/main/discover.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _contentController;

  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final AuthService _auth = AuthService();

  final List<String> _skillsTaught = [];
  final List<String> _skillsToLearn = [];
  bool _isLoading = false;

  final List<String> _suggestedSkills = [
    'Flutter',
    'Python',
    'JavaScript',
    'UI/UX',
    'Web Design',
    'Photography',
    'Guitar',
    'Piano',
    'English',
    'Spanish',
    'Cooking',
    'Fitness',
    'Video Editing',
    'Data Science',
    'Music',
    'Drawing',
  ];

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _contentController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..forward();

    // Pre-fill name from auth if available
    if (_auth.currentUser != null) {
      _nameController.text = _auth.currentUser!.name;
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    _contentController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  Future<void> _completeProfile() async {
    if (_nameController.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    if (_skillsTaught.isEmpty || _skillsToLearn.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one skill in each category')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Update profile
      final result = await _auth.updateProfile(
        name: _nameController.text.trim(),
        bio: _bioController.text.trim(),
      );

      if (!mounted) return;

      if (result['success']) {
        // Add skills
        for (var skill in _skillsTaught) {
          await _auth.addSkill(
            skillName: skill,
            skillType: 'teach',
            level: 'intermediate',
          );
        }

        for (var skill in _skillsToLearn) {
          await _auth.addSkill(
            skillName: skill,
            skillType: 'learn',
            level: 'beginner',
          );
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Profile completed!')),
        );

        // Navigate to main app
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DiscoverScreen()),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'])),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SizedBox(
        height: double.infinity,
        child: Stack(
          children: [
            // Animated Background
            Positioned(
              top: -80,
              right: -60,
              child: AnimatedBuilder(
                animation: _bgController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      40 * sin(_bgController.value * 2 * 3.14159),
                      60 * cos(_bgController.value * 2 * 3.14159),
                    ),
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.purpleAccent.withOpacity(0.25),
                            Colors.purpleAccent.withOpacity(0.05),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: AnimatedBuilder(
                animation: _bgController,
                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      50 * cos(_bgController.value * 2 * 3.14159),
                      70 * sin(_bgController.value * 2 * 3.14159),
                    ),
                    child: Container(
                      width: 250,
                      height: 250,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Colors.pinkAccent.withOpacity(0.2),
                            Colors.pinkAccent.withOpacity(0.05),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Main Content
            SafeArea(
              child: FadeTransition(
                opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _contentController,
                    curve: Curves.easeIn,
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),

                      // Header
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Complete Your Profile',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Setup your SkillSwap profile',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // Name Field
                      _buildLabel('Full Name'),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: 'Enter your name',
                          prefixIcon: const Icon(
                            Icons.person_outline,
                            color: Colors.purpleAccent,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.purpleAccent,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Bio Field
                      _buildLabel('Bio (Optional)'),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _bioController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Tell about yourself...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey.shade300),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Colors.grey.shade300,
                              width: 1.5,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Colors.purpleAccent,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Skills I Can Teach
                      _buildLabel('Skills I Can Teach'),
                      const SizedBox(height: 10),
                      _buildSkillDropdown(
                        'Select a skill',
                            (skill) {
                          setState(() {
                            if (!_skillsTaught.contains(skill)) {
                              _skillsTaught.add(skill);
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildSkillChips(
                        _skillsTaught,
                        Colors.purpleAccent,
                        true,
                      ),
                      const SizedBox(height: 28),

                      // Skills I Want to Learn
                      _buildLabel('Skills I Want to Learn'),
                      const SizedBox(height: 10),
                      _buildSkillDropdown(
                        'Select a skill',
                            (skill) {
                          setState(() {
                            if (!_skillsToLearn.contains(skill)) {
                              _skillsToLearn.add(skill);
                            }
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildSkillChips(
                        _skillsToLearn,
                        Colors.pinkAccent,
                        false,
                      ),
                      const SizedBox(height: 32),

                      // Complete Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _completeProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purpleAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 8,
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                              : const Text(
                            'Complete Profile',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildSkillDropdown(
      String hint,
      Function(String) onSelected,
      ) {
    return DropdownButton<String>(
      isExpanded: true,
      hint: Text(hint),
      items: _suggestedSkills.map((skill) {
        return DropdownMenuItem(
          value: skill,
          child: Text(skill),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          onSelected(value);
        }
      },
    );
  }

  Widget _buildSkillChips(
      List<String> skills,
      Color color,
      bool isTaught,
      ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: skills.map((skill) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            border: Border.all(color: color, width: 1.5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                skill,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () {
                  setState(() {
                    if (isTaught) {
                      _skillsTaught.remove(skill);
                    } else {
                      _skillsToLearn.remove(skill);
                    }
                  });
                },
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: color,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
