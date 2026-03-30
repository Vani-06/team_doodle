import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/garden_provider.dart';

class ObservationLogScreen extends ConsumerStatefulWidget {
  const ObservationLogScreen({super.key});

  @override
  ConsumerState<ObservationLogScreen> createState() =>
      _ObservationLogScreenState();
}

class _ObservationLogScreenState extends ConsumerState<ObservationLogScreen> {
  bool _sleptFourHours = false;
  bool _ateMeal = false;
  bool _drankWater = false;
  bool _isSaving = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final existingLog = ref.watch(observationNotifierProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE3EEF4), Color(0xFFF0F6F9), Color(0xFFEEF0FF)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ── Header ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.mutedBluLight),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            size: 20, color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '📋 Daily Observation',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          _todayFormatted(),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: existingLog.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Center(child: Text('$e')),
                  data: (log) {
                    // Pre-fill if already logged today
                    if (log != null && !_saved) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        setState(() {
                          _sleptFourHours = log.sleptFourHours;
                          _ateMeal = log.ateMeal;
                          _drankWater = log.drankWater;
                          _saved = true;
                        });
                      });
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          // Intro card
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.mutedBluLight),
                            ),
                            child: Row(
                              children: [
                                const Text('🌿', style: TextStyle(fontSize: 32)),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    'Take a moment to check in on her today. These small observations matter.',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(height: 1.5),
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(),
                          const SizedBox(height: 28),

                          // ── Toggle Questions ────────────────────────
                          _ObsToggle(
                            question: 'Did she sleep at least 4 hours?',
                            emoji: '🌙',
                            value: _sleptFourHours,
                            onChanged: (v) =>
                                setState(() => _sleptFourHours = v),
                            color: AppColors.lavenderLight,
                          ).animate(delay: 100.ms).fadeIn().slideX(begin: -0.2),
                          const SizedBox(height: 12),
                          _ObsToggle(
                            question: 'Did she eat a proper meal today?',
                            emoji: '🍲',
                            value: _ateMeal,
                            onChanged: (v) => setState(() => _ateMeal = v),
                            color: AppColors.warmPeachLight,
                          ).animate(delay: 200.ms).fadeIn().slideX(begin: -0.2),
                          const SizedBox(height: 12),
                          _ObsToggle(
                            question: 'Did she drink enough water?',
                            emoji: '💧',
                            value: _drankWater,
                            onChanged: (v) => setState(() => _drankWater = v),
                            color: AppColors.mutedBluLight,
                          ).animate(delay: 300.ms).fadeIn().slideX(begin: -0.2),

                          const SizedBox(height: 32),

                          // ── Save Button ─────────────────────────────
                          if (_saved && log != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppColors.sageGreenPale,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.sageGreenLight),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.check_circle_outline_rounded,
                                      color: AppColors.sageGreen, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Today's log saved ✅",
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.sageGreen,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ).animate().fadeIn()
                          else
                            GestureDetector(
                              onTap: _isSaving ? null : _saveLog,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.mutedBlue,
                                      AppColors.mutedBluLight,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.mutedBlue.withOpacity(0.35),
                                      blurRadius: 20,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: _isSaving
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          '🤍  Save Observation',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                            fontFamily: 'Nunito',
                                          ),
                                        ),
                                ),
                              ),
                            ).animate(delay: 400.ms).fadeIn(),

                          const SizedBox(height: 40),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveLog() async {
    setState(() => _isSaving = true);
    await ref.read(observationNotifierProvider.notifier).saveLog(
          sleptFourHours: _sleptFourHours,
          ateMeal: _ateMeal,
          drankWater: _drankWater,
        );
    if (mounted) {
      setState(() {
        _isSaving = false;
        _saved = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Observation saved! You\'re doing great 🌿'),
          backgroundColor: AppColors.sageGreen,
        ),
      );
    }
  }

  String _todayFormatted() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    final now = DateTime.now();
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }
}

class _ObsToggle extends StatelessWidget {
  final String question;
  final String emoji;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;

  const _ObsToggle({
    required this.question,
    required this.emoji,
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        decoration: BoxDecoration(
          color: value ? color.withOpacity(0.35) : Colors.white.withOpacity(0.75),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: value ? color : AppColors.sageGreenLight,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                question,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 52,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: value ? AppColors.sageGreen : AppColors.sageGreenPale,
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 22,
                  height: 22,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: value
                      ? const Icon(Icons.check, size: 13,
                          color: AppColors.sageGreen)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
