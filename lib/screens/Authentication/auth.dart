import 'package:flutter/material.dart';
import 'dart:math';

import '/screens/Authentication/login.dart';
import '/screens/Authentication/signup.dart';

class authScreen extends StatefulWidget {
  const authScreen({super.key});

  @override
  State<authScreen> createState() => _authScreenState();
}

class _authScreenState extends State<authScreen> with TickerProviderStateMixin {
  late AnimationController _circleController1;
  late AnimationController _circleController2;
  late AnimationController _circleController3;
  late AnimationController _contentController;

  @override
  void initState() {
    super.initState();

    _circleController1 = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();

    _circleController2 = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat();

    _circleController3 = AnimationController(
      duration: const Duration(seconds: 6),
      vsync: this,
    )..repeat();

    _contentController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _contentController.forward();
  }

  @override
  void dispose() {
    _circleController1.dispose();
    _circleController2.dispose();
    _circleController3.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Animated Background Circles
          Positioned(
            top: -100,
            right: -100,
            child: AnimatedBuilder(
              animation: _circleController1,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    50 * sin(_circleController1.value * 2 * 3.14159),
                    100 * cos(_circleController1.value * 2 * 3.14159),
                  ),
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.purpleAccent.withOpacity(0.3),
                          Colors.purpleAccent.withOpacity(0.1),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            bottom: -80,
            left: -80,
            child: AnimatedBuilder(
              animation: _circleController2,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    60 * cos(_circleController2.value * 2 * 3.14159),
                    80 * sin(_circleController2.value * 2 * 3.14159),
                  ),
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.pinkAccent.withOpacity(0.25),
                          Colors.pinkAccent.withOpacity(0.05),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            top: 100,
            left: -150,
            child: AnimatedBuilder(
              animation: _circleController3,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    40 * sin(_circleController3.value * 2 * 3.14159),
                    60 * cos(_circleController3.value * 2 * 3.14159),
                  ),
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.deepPurple.withOpacity(0.2),
                          Colors.deepPurple.withOpacity(0.05),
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
                CurvedAnimation(parent: _contentController, curve: Curves.easeIn),
              ),
              child: Column(
                children: [
                  // Logo Section
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Skill',
                                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                    color: Colors.purpleAccent,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 48,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Swap',
                                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                    color: Colors.pinkAccent,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 48,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Exchange Skills, Build Community',
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey.shade700,
                              letterSpacing: 0.5,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Button Section
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Login Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => LoginScreen()),);

                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purpleAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 8,
                              ),
                              child: Text(
                                'Login',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Sign Up Button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => SignUpScreen()),);
                              },
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Colors.pinkAccent,
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                'Sign Up',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.pinkAccent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

