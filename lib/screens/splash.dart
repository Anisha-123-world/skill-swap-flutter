import 'package:flutter/material.dart';
import 'dart:math';

import 'Authentication/auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AnimationController _circleController1;
  late AnimationController _circleController2;
  late AnimationController _circleController3;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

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

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );

    _fadeController.forward();
    _scaleController.forward();

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const authScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _circleController1.dispose();
    _circleController2.dispose();
    _circleController3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            height: double.infinity,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple.shade900,
                  Colors.deepPurple.shade600,
                  Colors.black87,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
          // Animated Background Circles
          Positioned(
            top: -100,
            right: -100,
            child: AnimatedBuilder(
              animation: _circleController1,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    50 * sin(_circleController1.value * 2 * pi),
                    100 * cos(_circleController1.value * 2 * pi),
                  ),
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.purpleAccent.withOpacity(0.2),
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
            bottom: -80,
            left: -80,
            child: AnimatedBuilder(
              animation: _circleController2,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(
                    60 * cos(_circleController2.value * 2 * pi),
                    80 * sin(_circleController2.value * 2 * pi),
                  ),
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.pinkAccent.withOpacity(0.15),
                          Colors.pinkAccent.withOpacity(0.03),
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
                    40 * sin(_circleController3.value * 2 * pi),
                    60 * cos(_circleController3.value * 2 * pi),
                  ),
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.deepPurple.withOpacity(0.15),
                          Colors.deepPurple.withOpacity(0.03),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Main Content
          FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Skill',
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Colors.purpleAccent,
                              fontWeight: FontWeight.w600,
                              fontSize: 56,
                              letterSpacing: 1.5,
                            ),
                          ),
                          TextSpan(
                            text: 'Swap',
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              color: Colors.pinkAccent,
                              fontWeight: FontWeight.w600,
                              fontSize: 56,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Subtitle
                    Text(
                      'Exchange Skills, Build Community',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white70,
                        fontSize: 16,
                        letterSpacing: 1,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 50),
                    // Loading Indicator
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white10,
                        ),
                        strokeWidth: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
