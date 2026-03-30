import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/hive_service.dart';

// ── Service Providers ──────────────────────────────────────────────────────
final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final hiveServiceProvider = Provider<HiveService>((ref) => HiveService());

// ── Auth State Stream ──────────────────────────────────────────────────────
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

// ── Current User Profile ───────────────────────────────────────────────────
final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final authState = await ref.watch(authStateProvider.future);
  if (authState == null) return null;
  return ref.read(authServiceProvider).getUserProfile(authState.uid);
});

// ── Auth Notifier ──────────────────────────────────────────────────────────
class AuthNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return ref.read(authServiceProvider).getUserProfile(user.uid);
  }

  Future<void> registerMother({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final profile = await ref.read(authServiceProvider).registerMother(
            email: email,
            password: password,
            displayName: displayName,
          );
      // Cache locally
      ref.read(hiveServiceProvider).saveUserRole(profile.role);
      ref.read(hiveServiceProvider).saveGardenCode(profile.gardenCode);
      return profile;
    });
  }

  Future<void> registerPartner({
    required String email,
    required String password,
    required String displayName,
    required String gardenCode,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final profile = await ref.read(authServiceProvider).registerPartner(
            email: email,
            password: password,
            displayName: displayName,
            gardenCode: gardenCode,
          );
      ref.read(hiveServiceProvider).saveUserRole(profile.role);
      ref.read(hiveServiceProvider).saveGardenCode(profile.gardenCode);
      return profile;
    });
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final profile = await ref.read(authServiceProvider).signIn(
            email: email,
            password: password,
          );
      ref.read(hiveServiceProvider).saveUserRole(profile.role);
      ref.read(hiveServiceProvider).saveGardenCode(profile.gardenCode);
      return profile;
    });
  }

  Future<void> signOut() async {
    await ref.read(authServiceProvider).signOut();
    await ref.read(hiveServiceProvider).clearAll();
    state = const AsyncData(null);
  }

  Future<void> sendPasswordReset(String email) async {
    await ref.read(authServiceProvider).sendPasswordResetEmail(email);
  }
}

final authNotifierProvider =
    AsyncNotifierProvider<AuthNotifier, UserProfile?>(() => AuthNotifier());
