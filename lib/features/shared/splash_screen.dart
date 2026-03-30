import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate to the next screen after animation completes (e.g., 3 seconds)
    Timer(const Duration(seconds: 3), () {
      // Navigates to the root or login screen. Adjust path as needed.
      if (mounted) {
        context.go('/onboarding'); 
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.sageGreen, // #F1F8E9
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The Seed that grows into a flower
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.warmPeach, // #FFF3E0
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa, // A plant/flower icon
                color: Colors.white,
                size: 40,
              ),
            )
            .animate()
            .scale(
              begin: const Offset(0.2, 0.2), 
              end: const Offset(1.0, 1.0),
              duration: 1500.ms,
              curve: Curves.easeOutBack,
            )
            .fadeIn(duration: 1000.ms)
            .then()
            .shimmer(duration: 1000.ms, color: Colors.white.withOpacity(0.5)),
            
            const SizedBox(height: 24),
            
            Text(
              'Bloom Together',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: AppColors.textPrimary,
              ),
            )
            .animate()
            .fadeIn(delay: 800.ms, duration: 800.ms)
            .slideY(begin: 0.5, end: 0, duration: 800.ms, curve: Curves.easeOut),
          ],
        ),
      ),
    );
  }
}
