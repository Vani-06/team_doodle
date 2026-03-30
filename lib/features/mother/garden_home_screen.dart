import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garden_provider.dart';

class GardenHomeScreen extends ConsumerStatefulWidget {
  const GardenHomeScreen({super.key});

  @override
  ConsumerState<GardenHomeScreen> createState() => _GardenHomeScreenState();
}

class _GardenHomeScreenState extends ConsumerState<GardenHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _rippleController;
  String? _lastTappedAction;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  Future<void> _tapVibe(String weather) async {
    HapticFeedback.mediumImpact();
    _rippleController.forward(from: 0);
    await ref.read(gardenNotifierProvider.notifier).updateVibeTap(weather);
  }

  Future<void> _wateringAction(String type) async {
    HapticFeedback.lightImpact();
    setState(() => _lastTappedAction = type);
    await ref.read(gardenNotifierProvider.notifier).addWateringAction(type);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _lastTappedAction = null);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    final garden = ref.watch(gardenStreamProvider);

    return Scaffold(
      body: garden.when(
        loading: () => const _GardenSkeleton(),
        error: (e, _) => Center(child: Text('$e')),
        data: (gardenData) {
          final weather = gardenData?.currentWeather ?? AppConstants.weatherSunny;
          return _GardenBody(
            weather: weather,
            floatController: _floatController,
            rippleController: _rippleController,
            onVibeTap: _tapVibe,
            onWateringAction: _wateringAction,
            lastAction: _lastTappedAction,
            displayName: profile.value?.displayName ?? 'Mama',
            gardenData: gardenData,
          );
        },
      ),
    );
  }
}

class _GardenBody extends StatelessWidget {
  final String weather;
  final AnimationController floatController;
  final AnimationController rippleController;
  final void Function(String) onVibeTap;
  final void Function(String) onWateringAction;
  final String? lastAction;
  final String displayName;
  final dynamic gardenData;

  const _GardenBody({
    required this.weather,
    required this.floatController,
    required this.rippleController,
    required this.onVibeTap,
    required this.onWateringAction,
    required this.lastAction,
    required this.displayName,
    required this.gardenData,
  });

  List<Color> get _weatherGradient => switch (weather) {
        AppConstants.weatherSunny => [
            const Color(0xFFFFFDE7),
            const Color(0xFFFFF8C4),
            const Color(0xFFE8F5E8),
          ],
        AppConstants.weatherCloudy => [
            const Color(0xFFE8F0F4),
            const Color(0xFFD4E8F0),
            const Color(0xFFE8EFF4),
          ],
        _ => [
            const Color(0xFFE0ECF4),
            const Color(0xFFCFDDE8),
            const Color(0xFFD8E6EE),
          ],
      };

  String get _weatherScene => switch (weather) {
        AppConstants.weatherSunny => '🌻🌸🌿🦋',
        AppConstants.weatherCloudy => '🌥️🌾🌿🐝',
        _ => '🌧️💧🌱🐸',
      };

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // Background gradient
        AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _weatherGradient,
            ),
          ),
        ),

        SafeArea(
          child: Column(
            children: [
              // ── App Bar ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hi, $displayName 🌸',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          _timeGreeting(),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const Spacer(),
                    _IconBtn(
                      icon: Icons.auto_stories_rounded,
                      onTap: () => context.go('/garden/greenhouse'),
                      tooltip: 'Greenhouse',
                    ),
                    const SizedBox(width: 8),
                    _IconBtn(
                      icon: Icons.settings_outlined,
                      onTap: () => context.go('/garden/settings'),
                      tooltip: 'Settings',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Garden Scene ──────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Main garden card
                      Expanded(
                        flex: 3,
                        child: _GardenCanvas(
                          weather: weather,
                          floatController: floatController,
                          scene: _weatherScene,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ── Vibe Tap ────────────────────────────────
                      _VibeSection(onTap: onVibeTap, current: weather),

                      const SizedBox(height: 20),

                      // ── Watering Actions ────────────────────────
                      _WateringActions(
                        onTap: onWateringAction,
                        lastAction: lastAction,
                      ),

                      const SizedBox(height: 16),

                      // ── Bottom Nav ──────────────────────────────
                      _BottomNav(),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // SOS floating button
        Positioned(
          bottom: 100,
          right: 20,
          child: _SosButton(),
        ),
      ],
    );
  }

  String _timeGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning 🌤️';
    if (h < 17) return 'Good afternoon ☀️';
    return 'Good evening 🌙';
  }
}

class _GardenCanvas extends StatelessWidget {
  final String weather;
  final AnimationController floatController;
  final String scene;

  const _GardenCanvas({
    required this.weather,
    required this.floatController,
    required this.scene,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: floatController,
      builder: (_, __) {
        final offset = (floatController.value - 0.5) * 12;
        return Container(
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            color: Colors.white.withOpacity(0.45),
            border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Ground strip
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 70,
                  decoration: BoxDecoration(
                    color: AppColors.sageGreenPale.withOpacity(0.7),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(32),
                    ),
                  ),
                ),
              ),

              // Floating emoji scene
              Center(
                child: Transform.translate(
                  offset: Offset(0, offset),
                  child: Text(
                    scene,
                    style: const TextStyle(fontSize: 56),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),

              // Weather overlay text
              Positioned(
                top: 16,
                left: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _weatherLabel(weather),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Nunito',
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _weatherLabel(String w) => switch (w) {
        'sunny' => '☀️ Blooming',
        'cloudy' => '⛅ Growing',
        _ => '🌧️ Resting',
      };
}

class _VibeSection extends StatelessWidget {
  final void Function(String) onTap;
  final String current;

  const _VibeSection({required this.onTap, required this.current});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How are you feeling?',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _VibeBtn(
              emoji: '☀️',
              label: 'Sunny',
              value: AppConstants.weatherSunny,
              isSelected: current == AppConstants.weatherSunny,
              onTap: onTap,
              color: const Color(0xFFFFE082),
            ),
            _VibeBtn(
              emoji: '⛅',
              label: 'Cloudy',
              value: AppConstants.weatherCloudy,
              isSelected: current == AppConstants.weatherCloudy,
              onTap: onTap,
              color: AppColors.mutedBluLight,
            ),
            _VibeBtn(
              emoji: '🌧️',
              label: 'Rainy',
              value: AppConstants.weatherRainy,
              isSelected: current == AppConstants.weatherRainy,
              onTap: onTap,
              color: const Color(0xFFB0C4CC),
            ),
          ],
        ),
      ],
    );
  }
}

class _VibeBtn extends StatefulWidget {
  final String emoji, label, value;
  final bool isSelected;
  final void Function(String) onTap;
  final Color color;

  const _VibeBtn({
    required this.emoji,
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
    required this.color,
  });

  @override
  State<_VibeBtn> createState() => _VibeBtnState();
}

class _VibeBtnState extends State<_VibeBtn> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap(widget.value);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : (widget.isSelected ? 1.08 : 1.0),
        duration: const Duration(milliseconds: 150),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 95,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: widget.isSelected ? widget.color : Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isSelected ? widget.color : Colors.white,
              width: 2,
            ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: widget.color.withOpacity(0.5),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Nunito',
                  color: widget.isSelected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WateringActions extends StatelessWidget {
  final void Function(String) onTap;
  final String? lastAction;

  const _WateringActions({required this.onTap, required this.lastAction});

  @override
  Widget build(BuildContext context) {
    final actions = [
      (AppConstants.actionDrankWater, '💧', 'Water'),
      (AppConstants.actionAteMeal, '🍲', 'Meal'),
      (AppConstants.actionRested, '💤', 'Rest'),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: actions.map((a) {
        final isDone = lastAction == a.$1;
        return GestureDetector(
          onTap: () => onTap(a.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 88,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: isDone
                  ? AppColors.sageGreen.withOpacity(0.15)
                  : Colors.white.withOpacity(0.65),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDone ? AppColors.sageGreen : AppColors.sageGreenLight,
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isDone ? '✅' : a.$2,
                  style: const TextStyle(fontSize: 22),
                ),
                const SizedBox(height: 4),
                Text(
                  isDone ? 'Done!' : a.$3,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Nunito',
                    color: isDone ? AppColors.sageGreen : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ).animate(target: isDone ? 1 : 0).scale(
                begin: const Offset(1, 1),
                end: const Offset(1.12, 1.12),
                duration: 150.ms,
              ),
        );
      }).toList(),
    );
  }
}

class _BottomNav extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavItem(icon: '🌿', label: 'Garden', onTap: () {}, isActive: true),
          _NavItem(
            icon: '📖',
            label: 'Journal',
            onTap: () => context.go('/garden/greenhouse'),
          ),
          _NavItem(
            icon: '📅',
            label: 'Seasons',
            onTap: () => context.go('/garden/seasons'),
          ),
          _NavItem(
            icon: '⚙️',
            label: 'Settings',
            onTap: () => context.go('/garden/settings'),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  final bool isActive;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.sageGreen.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                fontFamily: 'Nunito',
                color: isActive ? AppColors.sageGreen : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SosButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => context.go('/garden/sos'),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF8A80), Color(0xFFFF5252)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF5252).withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Center(
          child: Text('🚨', style: TextStyle(fontSize: 24)),
        ),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 2500.ms, color: Colors.white.withOpacity(0.4));
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  const _IconBtn({required this.icon, required this.onTap, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: tooltip,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.9)),
          ),
          child: Icon(icon, size: 20, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _GardenSkeleton extends StatelessWidget {
  const _GardenSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFFDE7), Color(0xFFE8F5E8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: const Center(
        child: Text('🌱', style: TextStyle(fontSize: 48)),
      ),
    ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1500.ms);
  }
}
