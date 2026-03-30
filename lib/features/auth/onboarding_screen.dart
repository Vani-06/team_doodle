import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF9F0),
              Color(0xFFE8F5E8),
              Color(0xFFE3EEF4),
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                const SizedBox(height: 24),
                // Floating decorative circles
                _FloatingOrbs(),
                const Spacer(),

                // Logo & Title
                Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [AppColors.sageGreenLight, AppColors.warmPeachLight],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.sageGreen.withOpacity(0.3),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text('🌸', style: TextStyle(fontSize: 44)),
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0.5, 0.5),
                          curve: Curves.elasticOut,
                          duration: 900.ms,
                        )
                        .fadeIn(),
                    const SizedBox(height: 20),
                    Text(
                      'Bloom Together',
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                    )
                        .animate(delay: 200.ms)
                        .fadeIn()
                        .slideY(begin: 0.3, curve: Curves.easeOut),
                    const SizedBox(height: 10),
                    Text(
                      'A gentle space for the two of you\nthrough the beautiful chaos.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                    )
                        .animate(delay: 400.ms)
                        .fadeIn()
                        .slideY(begin: 0.3, curve: Curves.easeOut),
                  ],
                ),

                const Spacer(),

                // Role Selection Cards
                Text(
                  'Who are you today?',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                )
                    .animate(delay: 600.ms)
                    .fadeIn(),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _RoleCard(
                        emoji: '🌸',
                        title: "I'm a\nNew Mom",
                        subtitle: 'The Garden',
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFFFF0F5),
                            Color(0xFFFFE4EC),
                          ],
                        ),
                        borderColor: AppColors.roseQuartzLight,
                        onTap: () =>
                            context.go('/auth/register?role=mother'),
                      ).animate(delay: 700.ms).fadeIn().slideX(begin: -0.3),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _RoleCard(
                        emoji: '🤍',
                        title: "I'm the\nSupport",
                        subtitle: 'The Trellis',
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFFE3EEF4),
                            Color(0xFFD4E8F0),
                          ],
                        ),
                        borderColor: AppColors.mutedBluLight,
                        onTap: () =>
                            context.go('/auth/register?role=partner'),
                      ).animate(delay: 800.ms).fadeIn().slideX(begin: 0.3),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Already have account
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already have an account? ',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    GestureDetector(
                      onTap: () => context.go('/auth/login'),
                      child: Text(
                        'Sign in',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.sageGreen,
                              fontWeight: FontWeight.w700,
                              decoration: TextDecoration.underline,
                              decorationColor: AppColors.sageGreen,
                            ),
                      ),
                    ),
                  ],
                ).animate(delay: 900.ms).fadeIn(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingOrbs extends StatefulWidget {
  @override
  State<_FloatingOrbs> createState() => _FloatingOrbsState();
}

class _FloatingOrbsState extends State<_FloatingOrbs>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => SizedBox(
        height: 160,
        child: Stack(
          children: [
            Positioned(
              left: 20,
              top: 20 + _animation.value,
              child: _Orb(size: 70, color: AppColors.warmPeachLight.withOpacity(0.7)),
            ),
            Positioned(
              right: 30,
              top: 10 - _animation.value,
              child: _Orb(size: 50, color: AppColors.sageGreenLight.withOpacity(0.6)),
            ),
            Positioned(
              right: 80,
              bottom: 0,
              child: _Orb(size: 35, color: AppColors.lavenderLight.withOpacity(0.5)),
            ),
            Positioned(
              left: 80,
              bottom: 10 + _animation.value * 0.5,
              child: _Orb(size: 28, color: AppColors.roseQuartzLight.withOpacity(0.5)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final Color color;
  const _Orb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _RoleCard extends StatefulWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final Color borderColor;
  final VoidCallback onTap;

  const _RoleCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.borderColor,
    required this.onTap,
  });

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: widget.borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: widget.borderColor.withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.emoji, style: const TextStyle(fontSize: 32)),
              const SizedBox(height: 12),
              Text(
                widget.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textHint,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
