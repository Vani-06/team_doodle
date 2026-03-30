import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../models/garden_data.dart';
import '../services/firestore_service.dart';
import 'auth_provider.dart';

// ── Service Provider ───────────────────────────────────────────────────────
final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());

// ── Garden Code from current user profile ─────────────────────────────────
final gardenCodeProvider = FutureProvider<String?>((ref) async {
  final profile = await ref.watch(userProfileProvider.future);
  return profile?.gardenCode;
});

// ── Realtime Garden Stream ─────────────────────────────────────────────────
final gardenStreamProvider = StreamProvider<GardenData?>((ref) async* {
  final profile = await ref.watch(userProfileProvider.future);
  if (profile == null || profile.gardenCode.isEmpty) {
    yield null;
    return;
  }
  yield* ref
      .watch(firestoreServiceProvider)
      .gardenStream(profile.gardenCode);
});

// ── Garden Notifier ────────────────────────────────────────────────────────
class GardenNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> updateVibeTap(String weather) async {
    final profile = await ref.read(userProfileProvider.future);
    if (profile == null) return;

    final moodScore = switch (weather) {
      AppConstants.weatherSunny => 0.75,
      AppConstants.weatherCloudy => 0.5,
      AppConstants.weatherRainy => 0.25,
      _ => 0.5,
    };

    await ref.read(firestoreServiceProvider).updateGardenWeather(
          gardenCode: profile.gardenCode,
          weather: weather,
          moodScore: moodScore,
        );
  }

  Future<void> addWateringAction(String actionType) async {
    final profile = await ref.read(userProfileProvider.future);
    if (profile == null) return;

    await ref.read(firestoreServiceProvider).addWateringAction(
          gardenCode: profile.gardenCode,
          actionType: actionType,
        );
  }

  Future<void> triggerSOS() async {
    final profile = await ref.read(userProfileProvider.future);
    if (profile == null) return;

    await ref.read(firestoreServiceProvider).triggerSOS(
          gardenCode: profile.gardenCode,
          motherUid: profile.uid,
        );
  }

  Future<void> updateWeatherFromJournal({
    required String weather,
    required double moodScore,
  }) async {
    final profile = await ref.read(userProfileProvider.future);
    if (profile == null) return;

    await ref.read(firestoreServiceProvider).updateGardenWeather(
          gardenCode: profile.gardenCode,
          weather: weather,
          moodScore: moodScore,
        );
  }
}

final gardenNotifierProvider =
    AsyncNotifierProvider<GardenNotifier, void>(() => GardenNotifier());

// ── Partner: Observation Log ───────────────────────────────────────────────
class ObservationNotifier extends AsyncNotifier<ObservationLog?> {
  @override
  Future<ObservationLog?> build() async {
    final profile = await ref.watch(userProfileProvider.future);
    if (profile == null) return null;

    final today = _todayKey();
    return ref.read(firestoreServiceProvider).getObservationLog(
          gardenCode: profile.gardenCode,
          date: today,
        );
  }

  Future<void> saveLog({
    required bool sleptFourHours,
    required bool ateMeal,
    required bool drankWater,
  }) async {
    final profile = await ref.read(userProfileProvider.future);
    if (profile == null) return;

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final today = _todayKey();
      await ref.read(firestoreServiceProvider).saveObservationLog(
            gardenCode: profile.gardenCode,
            date: today,
            sleptFourHours: sleptFourHours,
            ateMeal: ateMeal,
            drankWater: drankWater,
            partnerUid: profile.uid,
          );
      return ObservationLog(
        id: today,
        date: today,
        sleptFourHours: sleptFourHours,
        ateMeal: ateMeal,
        drankWater: drankWater,
        completedBy: profile.uid,
        timestamp: DateTime.now(),
      );
    });
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}

final observationNotifierProvider =
    AsyncNotifierProvider<ObservationNotifier, ObservationLog?>(
        () => ObservationNotifier());
