import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants/app_constants.dart';
import '../models/garden_data.dart';
import '../models/user_profile.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Garden Stream ─────────────────────────────────────────────────────────
  Stream<GardenData> gardenStream(String gardenCode) {
    return _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .snapshots()
        .map((doc) => GardenData.fromFirestore(doc));
  }

  // ── Update Weather & Mood Score ───────────────────────────────────────────
  Future<void> updateGardenWeather({
    required String gardenCode,
    required String weather,
    required double moodScore,
  }) async {
    await _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .update({
      AppConstants.fieldWeather: weather,
      AppConstants.fieldMoodScore: moodScore,
      AppConstants.fieldLastUpdated: FieldValue.serverTimestamp(),
    });
  }

  // ── Log Watering Action ───────────────────────────────────────────────────
  Future<void> addWateringAction({
    required String gardenCode,
    required String actionType,
  }) async {
    await _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .update({
      AppConstants.fieldWateringActions: FieldValue.arrayUnion([
        {
          'type': actionType,
          'timestamp': DateTime.now().toIso8601String(),
        }
      ]),
      AppConstants.fieldLastUpdated: FieldValue.serverTimestamp(),
    });
  }

  // ── User Profile Stream ───────────────────────────────────────────────────
  Stream<UserProfile> userProfileStream(String uid) {
    return _db
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .snapshots()
        .map((doc) => UserProfile.fromFirestore(doc));
  }

  // ── Update Share Setting ──────────────────────────────────────────────────
  Future<void> updateShareSetting({
    required String uid,
    required bool shareWeather,
  }) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).update({
      AppConstants.fieldShareWeather: shareWeather,
    });
  }

  // ── Save Observation Log ──────────────────────────────────────────────────
  Future<void> saveObservationLog({
    required String gardenCode,
    required String date,
    required bool sleptFourHours,
    required bool ateMeal,
    required bool drankWater,
    required String partnerUid,
  }) async {
    await _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .collection(AppConstants.observationsCollection)
        .doc(date)
        .set({
      'date': date,
      'sleptFourHours': sleptFourHours,
      'ateMeal': ateMeal,
      'drankWater': drankWater,
      'completedBy': partnerUid,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // ── Get Observation Log ───────────────────────────────────────────────────
  Future<ObservationLog?> getObservationLog({
    required String gardenCode,
    required String date,
  }) async {
    final doc = await _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .collection(AppConstants.observationsCollection)
        .doc(date)
        .get();

    if (!doc.exists) return null;
    return ObservationLog.fromFirestore(doc);
  }

  // ── Get Observations Range (for Seasons Board) ────────────────────────────
  Future<List<ObservationLog>> getObservationsRange({
    required String gardenCode,
    required DateTime from,
    required DateTime to,
  }) async {
    final snapshot = await _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .collection(AppConstants.observationsCollection)
        .where('timestamp', isGreaterThanOrEqualTo: Timestamp.fromDate(from))
        .where('timestamp', isLessThanOrEqualTo: Timestamp.fromDate(to))
        .orderBy('timestamp')
        .get();

    return snapshot.docs.map(ObservationLog.fromFirestore).toList();
  }

  // ── Get Garden Snapshots (for Seasons Board) ──────────────────────────────
  Stream<List<Map<String, dynamic>>> seasonsBoardStream(String gardenCode) {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .collection(AppConstants.observationsCollection)
        .where('timestamp',
            isGreaterThanOrEqualTo: Timestamp.fromDate(thirtyDaysAgo))
        .orderBy('timestamp')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  // ── Trigger SOS (send partner notification via Cloud Function) ───────────
  Future<void> triggerSOS({
    required String gardenCode,
    required String motherUid,
  }) async {
    // Write an SOS event — Cloud Function listens and sends FCM to partner
    await _db
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode)
        .collection('sos_events')
        .add({
      'motherUid': motherUid,
      'timestamp': FieldValue.serverTimestamp(),
      'processed': false,
    });
  }
}
