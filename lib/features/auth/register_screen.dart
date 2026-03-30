import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../widgets/bloom_text_field.dart';
import '../widgets/bloom_button.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String role;
  const RegisterScreen({super.key, required this.role});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _gardenCodeCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  bool get isMother => widget.role == 'mother';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _gardenCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    if (isMother) {
      await ref.read(authNotifierProvider.notifier).registerMother(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            displayName: _nameCtrl.text.trim(),
          );
    } else {
      await ref.read(authNotifierProvider.notifier).registerPartner(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            displayName: _nameCtrl.text.trim(),
            gardenCode: _gardenCodeCtrl.text.trim().toUpperCase(),
          );
    }

    if (mounted) setState(() => _isLoading = false);

    final authState = ref.read(authNotifierProvider);
    if (authState.hasError && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authState.error.toString().replaceAll('Exception: ', '')),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final headerColor = isMother ? AppColors.roseQuartz : AppColors.mutedBlue;
    final headerEmoji = isMother ? '🌸' : '🤍';
    final headerTitle = isMother ? "Create your\nGarden" : "Join the\nGarden";
    final headerSub = isMother
        ? "Your safe, private space to bloom."
        : "Enter the Garden Code from your partner.";

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isMother
                ? [const Color(0xFFFFF5F8), const Color(0xFFFFF0F0)]
                : [const Color(0xFFE3EEF4), const Color(0xFFF0F6F9)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () => context.go('/onboarding'),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: headerColor.withOpacity(0.3)),
                      ),
                      child: Icon(Icons.arrow_back_rounded,
                          color: AppColors.textPrimary, size: 20),
                    ),
                  ),
                  const SizedBox(height: 36),
                  Text(headerEmoji, style: const TextStyle(fontSize: 44))
                      .animate()
                      .scale(curve: Curves.elasticOut, duration: 700.ms),
                  const SizedBox(height: 16),
                  Text(
                    headerTitle,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                  ).animate(delay: 100.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 8),
                  Text(
                    headerSub,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ).animate(delay: 200.ms).fadeIn(),
                  const SizedBox(height: 36),

                  // Name
                  BloomTextField(
                    controller: _nameCtrl,
                    label: 'Your first name',
                    hint: isMother ? 'e.g. Priya' : 'e.g. Rohan',
                    prefixIcon: Icons.person_outline_rounded,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Name is required';
                      return null;
                    },
                  ).animate(delay: 250.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 16),

                  // Email
                  BloomTextField(
                    controller: _emailCtrl,
                    label: 'Email',
                    hint: 'your@email.com',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.mail_outline_rounded,
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email is required';
                      if (!v.contains('@')) return 'Enter a valid email';
                      return null;
                    },
                  ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 16),

                  // Password
                  BloomTextField(
                    controller: _passwordCtrl,
                    label: 'Password',
                    hint: '••••••••',
                    obscureText: _obscurePassword,
                    prefixIcon: Icons.lock_outline_rounded,
                    suffixIcon: GestureDetector(
                      onTap: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      child: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.textHint,
                        size: 20,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password is required';
                      if (v.length < 6) return 'At least 6 characters';
                      return null;
                    },
                  ).animate(delay: 350.ms).fadeIn().slideY(begin: 0.2),

                  // Garden Code (Partner only)
                  if (!isMother) ...[
                    const SizedBox(height: 16),
                    BloomTextField(
                      controller: _gardenCodeCtrl,
                      label: 'Garden Code',
                      hint: 'e.g. AB3XYZ',
                      prefixIcon: Icons.yard_outlined,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Garden code is required';
                        if (v.length != 6) return 'Must be 6 characters';
                        return null;
                      },
                    ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.2),
                    const SizedBox(height: 8),
                    Text(
                      '💡 Ask your partner for their 6-letter code from their Settings screen.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textHint,
                          ),
                    ).animate(delay: 450.ms).fadeIn(),
                  ],

                  // Garden Code display (Mother — will show after registration)
                  if (isMother) ...[
                    const SizedBox(height: 20),
                    _GardenCodePreviewCard(),
                  ],

                  const SizedBox(height: 36),
                  BloomButton(
                    label: isMother ? 'Plant My Garden 🌱' : 'Join the Garden 🤍',
                    isLoading: _isLoading,
                    color: isMother ? AppColors.roseQuartz : AppColors.mutedBlue,
                    onTap: _register,
                  ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.2),
                  const SizedBox(height: 20),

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
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: isMother
                                    ? AppColors.roseQuartz
                                    : AppColors.mutedBlue,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ).animate(delay: 600.ms).fadeIn(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GardenCodePreviewCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sageGreenPale,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.sageGreenLight),
      ),
      child: Row(
        children: [
          const Text('🌿', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'After creating your garden, you\'ll get a unique Garden Code to share with your partner from Settings.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
