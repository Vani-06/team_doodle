import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/garden_provider.dart';

class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  bool _sent = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _triggerSOS() async {
    HapticFeedback.heavyImpact();
    setState(() => _isLoading = true);

    await ref.read(gardenNotifierProvider.notifier).triggerSOS();

    if (mounted) {
      setState(() {
        _isLoading = false;
        _sent = true;
      });
      HapticFeedback.heavyImpact();
      await Future.delayed(const Duration(milliseconds: 300));
      HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.4,
            colors: [
              Color(0xFFFFF5F5),
              Color(0xFFFFE5E5),
              Color(0xFFFFF5F8),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.roseQuartzLight),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            size: 20, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                if (!_sent) ...[
                  // ── Before sending ─────────────────────────────
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (_, __) {
                      final scale = 1.0 + _pulseController.value * 0.06;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.roseQuartzPale,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    AppColors.roseQuartz.withOpacity(0.3 +
                                        _pulseController.value * 0.2),
                                blurRadius: 40 + _pulseController.value * 20,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: GestureDetector(
                            onTap: _isLoading ? null : _triggerSOS,
                            child: Container(
                              margin: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFFFF8A80),
                                    Color(0xFFFF5252),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFF5252)
                                        .withOpacity(0.5),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 3)
                                    : const Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('🚨',
                                              style:
                                                  TextStyle(fontSize: 40)),
                                          SizedBox(height: 6),
                                          Text(
                                            'SEND\nLIGHTHOUSE',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'Nunito',
                                              letterSpacing: 1,
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 40),
                  Text(
                    'You are not alone.',
                    style:
                        Theme.of(context).textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(),
                  const SizedBox(height: 12),
                  Text(
                    'Tapping the Lighthouse will send an\nimmediate alert to your partner.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.6,
                        ),
                    textAlign: TextAlign.center,
                  ).animate(delay: 200.ms).fadeIn(),
                ] else ...[
                  // ── After sending ────────────────────────────────
                  const Text('🤍', style: TextStyle(fontSize: 80))
                      .animate()
                      .scale(
                          begin: const Offset(0, 0),
                          curve: Curves.elasticOut,
                          duration: 900.ms),
                  const SizedBox(height: 32),
                  Text(
                    'Your partner has\nbeen notified.',
                    style:
                        Theme.of(context).textTheme.displaySmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
                    textAlign: TextAlign.center,
                  ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 16),
                  Text(
                    'They\'re on their way. You\'ve got this. 🌱',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                    textAlign: TextAlign.center,
                  ).animate(delay: 600.ms).fadeIn(),
                  const SizedBox(height: 40),
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.sageGreenPale,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: AppColors.sageGreenLight),
                      ),
                      child: Text(
                        'Back to my Garden 🌿',
                        style:
                            Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: AppColors.sageGreen,
                                ),
                      ),
                    ),
                  ).animate(delay: 800.ms).fadeIn(),
                ],

                const Spacer(),

                // Emergency reminder
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.roseQuartzLight),
                  ),
                  child: Row(
                    children: [
                      const Text('📞', style: TextStyle(fontSize: 20)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'If you or someone is in immediate danger, call emergency services.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    height: 1.5,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
