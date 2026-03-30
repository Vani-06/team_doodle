import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/mother/garden_home_screen.dart';
import '../../features/mother/greenhouse_screen.dart';
import '../../features/mother/sos_screen.dart';
import '../../features/partner/partner_home_screen.dart';
import '../../features/partner/observation_log_screen.dart';
import '../../features/partner/education_hub_screen.dart';
import '../../features/shared/seasons_board_screen.dart';
import '../../features/shared/settings_screen.dart';
import '../../features/shared/splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authNotifier.value != null;
      final isLoading = authNotifier.isLoading;
      final isSplash = state.matchedLocation == '/splash';
      final isAuthRoute = state.matchedLocation.startsWith('/auth') ||
          state.matchedLocation == '/onboarding';

      if (isSplash) return null; // Allow splash screen regardless of auth state

      if (isLoading) return null;

      if (!isLoggedIn && !isAuthRoute) return '/onboarding';

      if (isLoggedIn && isAuthRoute) {
        final role = authNotifier.value?.role;
        return role == 'partner' ? '/partner' : '/garden';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      // ── Auth ────────────────────────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/auth/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/register',
        name: 'register',
        builder: (context, state) {
          final role = state.uri.queryParameters['role'] ?? 'mother';
          return RegisterScreen(role: role);
        },
      ),

      // ── Mother Flow ──────────────────────────────────────────────────
      GoRoute(
        path: '/garden',
        name: 'garden',
        builder: (context, state) => const GardenHomeScreen(),
        routes: [
          GoRoute(
            path: 'greenhouse',
            name: 'greenhouse',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const GreenhouseScreen(),
              transitionsBuilder: (ctx, anim, _, child) => SlideTransition(
                position: Tween(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: anim,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              ),
            ),
          ),
          GoRoute(
            path: 'sos',
            name: 'sos',
            builder: (context, state) => const SosScreen(),
          ),
          GoRoute(
            path: 'seasons',
            name: 'seasons-mother',
            builder: (context, state) => const SeasonsBoardScreen(),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings-mother',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),

      // ── Partner Flow ─────────────────────────────────────────────────
      GoRoute(
        path: '/partner',
        name: 'partner',
        builder: (context, state) => const PartnerHomeScreen(),
        routes: [
          GoRoute(
            path: 'observation',
            name: 'observation',
            pageBuilder: (context, state) => CustomTransitionPage(
              child: const ObservationLogScreen(),
              transitionsBuilder: (ctx, anim, _, child) => SlideTransition(
                position: Tween(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: anim,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              ),
            ),
          ),
          GoRoute(
            path: 'edu',
            name: 'edu-hub',
            builder: (context, state) => const EducationHubScreen(),
          ),
          GoRoute(
            path: 'seasons',
            name: 'seasons-partner',
            builder: (context, state) => const SeasonsBoardScreen(),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings-partner',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );
});
