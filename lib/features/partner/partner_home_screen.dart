import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garden_provider.dart';

class PartnerHomeScreen extends ConsumerWidget {
  const PartnerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final garden = ref.watch(gardenStreamProvider);

    return Scaffold(
      body: garden.when(
        loading: () => Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFE3EEF4), Color(0xFFF0F6F9)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: const Center(
            child: Text('🤍', style: TextStyle(fontSize: 48)),
          ),
        ).animate(onPlay: (c) => c.repeat()).shimmer(duration: 1500.ms),
        error: (e, _) => Center(child: Text('$e')),
        data: (gardenData) {
          final weather = gardenData?.currentWeather ?? 'sunny';
          final name = profile.value?.displayName ?? 'Partner';
          return _PartnerBody(
            weather: weather,
            displayName: name,
            gardenData: gardenData,
          );
        },
      ),
    );
  }
}

class _PartnerBody extends StatelessWidget {
  final String weather;
  final String displayName;
  final dynamic gardenData;

  const _PartnerBody({
    required this.weather,
    required this.displayName,
    required this.gardenData,
  });

  List<Color> get _weatherGradient => switch (weather) {
        'sunny' => [const Color(0xFFFFFDE7), const Color(0xFFFFF8C4), const Color(0xFFE3EEF4)],
        'cloudy' => [const Color(0xFFE8F0F4), const Color(0xFFD4E8F0), const Color(0xFFE8EFF4)],
        _ => [const Color(0xFFE0ECF4), const Color(0xFFCFDDE8), const Color(0xFFD8E6EE)],
      };

  List<String> get _missionPool => switch (weather) {
        'sunny' => AppConstants.missionsSunny,
        'cloudy' => AppConstants.missionsCloudy,
        _ => AppConstants.missionsRainy,
      };

  String get _todayMission {
    final idx = DateTime.now().day % _missionPool.length;
    return _missionPool[idx];
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _weatherGradient,
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // ── App Bar ─────────────────────────────────────────
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hi, $displayName 🤍',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'The Trellis',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => context.go('/partner/settings'),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white),
                        ),
                        child: const Icon(Icons.settings_outlined,
                            size: 20, color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Garden Mirror ────────────────────────────────────
                Text(
                  "Her garden today",
                  style: Theme.of(context).textTheme.headlineSmall,
                ).animate().fadeIn(),
                const SizedBox(height: 12),
                _MirrorGardenCard(weather: weather)
                    .animate(delay: 100.ms)
                    .fadeIn()
                    .slideY(begin: 0.2),
                const SizedBox(height: 24),

                // ── Daily Mission ────────────────────────────────────
                Text(
                  "Your mission today 🌿",
                  style: Theme.of(context).textTheme.headlineSmall,
                ).animate(delay: 150.ms).fadeIn(),
                const SizedBox(height: 12),
                _MissionCard(mission: _todayMission, weather: weather)
                    .animate(delay: 200.ms)
                    .fadeIn()
                    .slideY(begin: 0.2),
                const SizedBox(height: 24),

                // ── Quick Actions Row ────────────────────────────────
                Text(
                  "Quick actions",
                  style: Theme.of(context).textTheme.headlineSmall,
                ).animate(delay: 250.ms).fadeIn(),
                const SizedBox(height: 12),
                _QuickActionsRow().animate(delay: 300.ms).fadeIn(),
                const SizedBox(height: 24),

                // ── Bottom Nav ─────────────────────────────────────
                _PartnerBottomNav().animate(delay: 350.ms).fadeIn(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MirrorGardenCard extends StatefulWidget {
  final String weather;
  const _MirrorGardenCard({required this.weather});

  @override
  State<_MirrorGardenCard> createState() => _MirrorGardenCardState();
}

class _MirrorGardenCardState extends State<_MirrorGardenCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatCtrl;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  String get _scene => switch (widget.weather) {
        'sunny' => '🌻🌸🌿🦋',
        'cloudy' => '🌥️🌾🌿🐝',
        _ => '🌧️💧🌱🐸',
      };

  String get _label => switch (widget.weather) {
        'sunny' => '☀️ She\'s blooming',
        'cloudy' => '⛅ She\'s growing',
        _ => '🌧️ She needs care',
      };

  Color get _bgColor => switch (widget.weather) {
        'sunny' => const Color(0xFFFFFDE7),
        'cloudy' => const Color(0xFFE3EEF4),
        _ => const Color(0xFFE0ECF4),
      };

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _floatCtrl,
      builder: (_, __) {
        final offset = (_floatCtrl.value - 0.5) * 10;
        return Container(
          height: 160,
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.8), width: 1.5),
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
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.sageGreenPale.withOpacity(0.6),
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(28),
                    ),
                  ),
                ),
              ),
              Center(
                child: Transform.translate(
                  offset: Offset(0, offset),
                  child: Text(
                    _scene,
                    style: const TextStyle(fontSize: 44),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _label,
                    style: const TextStyle(
                      fontSize: 12,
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
}

class _MissionCard extends StatefulWidget {
  final String mission;
  final String weather;
  const _MissionCard({required this.mission, required this.weather});

  @override
  State<_MissionCard> createState() => _MissionCardState();
}

class _MissionCardState extends State<_MissionCard> {
  bool _completed = false;

  Color get _accentColor => switch (widget.weather) {
        'sunny' => AppColors.sageGreen,
        'cloudy' => AppColors.mutedBlue,
        _ => AppColors.roseQuartz,
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _completed = !_completed),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _completed
              ? AppColors.sageGreenPale
              : Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _completed ? AppColors.sageGreen : _accentColor.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _completed ? AppColors.sageGreen : _accentColor.withOpacity(0.1),
                border: Border.all(
                  color: _completed ? AppColors.sageGreen : _accentColor,
                  width: 2,
                ),
              ),
              child: Center(
                child: Icon(
                  _completed ? Icons.check_rounded : Icons.flag_outlined,
                  color: _completed ? Colors.white : _accentColor,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _completed ? 'Mission complete! 🎉' : 'Today\'s mission',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _completed
                              ? AppColors.sageGreen
                              : AppColors.textHint,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.mission,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      ('📋', 'Log\nObservation', () => context.go('/partner/observation')),
      ('📚', 'Education\nHub', () => context.go('/partner/edu')),
      ('📅', 'Seasons\nBoard', () => context.go('/partner/seasons')),
    ];

    return Row(
      children: List.generate(actions.length, (i) {
        final a = actions[i];
        final isLast = i == actions.length - 1;
        return Expanded(
          child: GestureDetector(
            onTap: a.$3,
            child: Container(
              margin: EdgeInsets.only(right: isLast ? 0 : 8),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.75),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.mutedBluLight),
              ),
              child: Column(
                children: [
                  Text(a.$1, style: const TextStyle(fontSize: 28)),
                  const SizedBox(height: 6),
                  Text(
                    a.$2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Nunito',
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}


class _PartnerBottomNav extends StatelessWidget {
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
          _PNavItem(icon: '🌿', label: 'Garden', onTap: () {}, isActive: true),
          _PNavItem(icon: '📋', label: 'Log', onTap: () => context.go('/partner/observation')),
          _PNavItem(icon: '📚', label: 'Learn', onTap: () => context.go('/partner/edu')),
          _PNavItem(icon: '📅', label: 'Seasons', onTap: () => context.go('/partner/seasons')),
        ],
      ),
    );
  }
}

class _PNavItem extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  final bool isActive;

  const _PNavItem({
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
          color: isActive ? AppColors.mutedBlue.withOpacity(0.15) : Colors.transparent,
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
                color: isActive ? AppColors.mutedBlue : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
