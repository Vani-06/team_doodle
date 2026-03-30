import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garden_provider.dart';


class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    setState(() => _isSigningOut = true);
    await ref.read(authNotifierProvider.notifier).signOut();
    if (mounted) context.go('/onboarding');
  }

  Future<void> _toggleShare(bool value, String uid) async {
    HapticFeedback.lightImpact();
    await ref
        .read(firestoreServiceProvider)
        .updateShareSetting(uid: uid, shareWeather: value);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFAF7F4), Color(0xFFE8F5E8)],
          ),
        ),
        child: SafeArea(
          child: profile.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (user) {
              if (user == null) return const SizedBox.shrink();
              final isMother = user.isMother;

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // ── Back ─────────────────────────────────────────
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.sageGreenLight),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                            size: 20, color: AppColors.textPrimary),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ── Profile Card ──────────────────────────────────
                    _ProfileCard(user: user).animate().fadeIn(),
                    const SizedBox(height: 28),

                    // ── Garden Code (mothers only) ────────────────────
                    if (isMother) ...[
                      Text(
                        '🌿 Garden Gates',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ).animate().fadeIn(delay: 100.ms),
                      const SizedBox(height: 12),
                      _GardenCodeCard(code: user.gardenCode)
                          .animate(delay: 120.ms)
                          .fadeIn()
                          .slideY(begin: 0.2),
                      const SizedBox(height: 20),

                      // ── Privacy Toggle ───────────────────────────────
                      Text(
                        '🔒 Privacy',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ).animate().fadeIn(delay: 150.ms),
                      const SizedBox(height: 12),
                      _PrivacyToggleCard(
                        value: user.shareWeatherWithPartner,
                        onChanged: (v) => _toggleShare(v, user.uid),
                      ).animate(delay: 180.ms).fadeIn().slideY(begin: 0.2),
                      const SizedBox(height: 8),
                      _PrivacyWarningBanner(
                              sharing: user.shareWeatherWithPartner)
                          .animate(delay: 200.ms)
                          .fadeIn(),
                      const SizedBox(height: 20),
                    ],

                    // ── Account ───────────────────────────────────────
                    Text(
                      '⚙️ Account',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ).animate().fadeIn(delay: 220.ms),
                    const SizedBox(height: 12),
                    _SettingsCard(
                      children: [
                        _SettingsRow(
                          icon: '📧',
                          label: 'Email',
                          trailing: Text(
                            user.email,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(color: AppColors.textHint),
                          ),
                        ),
                        const Divider(height: 1, color: Color(0xFFF0EDE9)),
                        _SettingsRow(
                          icon: isMother ? '🌸' : '🤍',
                          label: 'Role',
                          trailing: Text(
                            isMother ? 'The Garden' : 'The Trellis',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: isMother
                                      ? AppColors.roseQuartz
                                      : AppColors.mutedBlue,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ).animate(delay: 240.ms).fadeIn(),
                    const SizedBox(height: 20),

                    // ── About ─────────────────────────────────────────
                    Text(
                      '💐 About',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ).animate().fadeIn(delay: 260.ms),
                    const SizedBox(height: 12),
                    _SettingsCard(
                      children: [
                        _SettingsRow(icon: '🌱', label: 'Version', trailing: const Text('1.0.0', style: TextStyle(fontFamily: 'Nunito', fontSize: 13, color: AppColors.textHint))),
                        const Divider(height: 1, color: Color(0xFFF0EDE9)),
                        _SettingsRow(icon: '🔒', label: 'Privacy Policy', trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 20)),
                        const Divider(height: 1, color: Color(0xFFF0EDE9)),
                        _SettingsRow(icon: '📜', label: 'Terms of Service', trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 20)),
                      ],
                    ).animate(delay: 280.ms).fadeIn(),
                    const SizedBox(height: 28),

                    // ── Sign Out ─────────────────────────────────────
                    GestureDetector(
                      onTap: _isSigningOut ? null : _signOut,
                      child: Container(
                        width: double.infinity,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                              color: AppColors.error.withOpacity(0.3),
                              width: 1.5),
                        ),
                        child: Center(
                          child: _isSigningOut
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.error),
                                )
                              : const Text(
                                  '🚪  Sign Out',
                                  style: TextStyle(
                                    fontFamily: 'Nunito',
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.error,
                                  ),
                                ),
                        ),
                      ),
                    ).animate(delay: 320.ms).fadeIn(),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Profile Card ─────────────────────────────────────────────────────────────
class _ProfileCard extends StatelessWidget {
  final dynamic user;
  const _ProfileCard({required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: user.isMother
            ? const LinearGradient(
                colors: [Color(0xFFFFF0F5), Color(0xFFFFE4EC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [Color(0xFFE3EEF4), Color(0xFFD4E8F0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: user.isMother
              ? AppColors.roseQuartzLight
              : AppColors.mutedBluLight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.7),
            ),
            child: Center(
              child: Text(
                user.isMother ? '🌸' : '🤍',
                style: const TextStyle(fontSize: 30),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  user.isMother ? 'The Garden 🌿' : 'The Trellis 🌱',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Garden Code Card ──────────────────────────────────────────────────────────
class _GardenCodeCard extends StatefulWidget {
  final String code;
  const _GardenCodeCard({required this.code});

  @override
  State<_GardenCodeCard> createState() => _GardenCodeCardState();
}

class _GardenCodeCardState extends State<_GardenCodeCard> {
  bool _copied = false;

  void _copy() {
    Clipboard.setData(ClipboardData(text: widget.code));
    HapticFeedback.lightImpact();
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.sageGreenPale,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.sageGreenLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share with your partner',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.sageGreen,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.sageGreenLight),
                  ),
                  child: Text(
                    widget.code,
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4,
                      color: AppColors.sageGreen,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _copy,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _copied ? AppColors.sageGreen : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.sageGreenLight),
                  ),
                  child: Icon(
                    _copied
                        ? Icons.check_rounded
                        : Icons.copy_rounded,
                    color:
                        _copied ? Colors.white : AppColors.sageGreen,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '💡 Your partner enters this code when registering.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}

// ── Privacy Toggle ────────────────────────────────────────────────────────────
class _PrivacyToggleCard extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrivacyToggleCard({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.sageGreenLight),
      ),
      child: Row(
        children: [
          const Text('🌤️', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Share garden weather',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Let your partner see your mood & weather',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

// ── Privacy Warning Banner ────────────────────────────────────────────────────
class _PrivacyWarningBanner extends StatelessWidget {
  final bool sharing;
  const _PrivacyWarningBanner({required this.sharing});

  @override
  Widget build(BuildContext context) {
    if (sharing) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.sageGreenPale,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.sageGreenLight),
        ),
        child: Row(
          children: [
            const Icon(Icons.check_circle_outline_rounded,
                color: AppColors.sageGreen, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Your partner can see your garden weather & mood score.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.sageGreen),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warmPeachPale,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warmPeachLight),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded,
              color: AppColors.warmPeach, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Garden gates are closed. Your partner cannot see your data. Firestore rules enforce this.',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.warmPeach, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Reusable Card & Row ───────────────────────────────────────────────────────
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.sageGreenLight),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final String icon;
  final String label;
  final Widget trailing;

  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
