import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:uuid/uuid.dart';

import '../models/user_profile.dart';
import '../core/constants/app_constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ── Register Mother ──────────────────────────────────────────────────────
  Future<UserProfile> registerMother({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final gardenCode = _generateGardenCode();
    final fcmToken = await _getFcmToken();

    final profile = UserProfile(
      uid: uid,
      displayName: displayName,
      email: email,
      role: AppConstants.roleMother,
      gardenCode: gardenCode,
      shareWeatherWithPartner: true,
      fcmToken: fcmToken,
    );

    final batch = _firestore.batch();

    // Create user doc
    batch.set(
      _firestore.collection(AppConstants.usersCollection).doc(uid),
      profile.toFirestore(),
    );

    // Create garden doc
    batch.set(
      _firestore.collection(AppConstants.gardensCollection).doc(gardenCode),
      {
        'motherUid': uid,
        'partnerUid': null,
        'currentWeather': AppConstants.weatherSunny,
        'moodScore': 0.5,
        'lastUpdated': FieldValue.serverTimestamp(),
        'wateringActions': [],
      },
    );

    await batch.commit();
    await credential.user!.updateDisplayName(displayName);

    return profile;
  }

  // ── Register Partner ─────────────────────────────────────────────────────
  Future<UserProfile> registerPartner({
    required String email,
    required String password,
    required String displayName,
    required String gardenCode,
  }) async {
    // Verify garden code exists
    final gardenDoc = await _firestore
        .collection(AppConstants.gardensCollection)
        .doc(gardenCode.toUpperCase())
        .get();

    if (!gardenDoc.exists) {
      throw Exception('Garden code not found. Please check with your partner.');
    }

    final existingPartner = gardenDoc.data()?['partnerUid'];
    if (existingPartner != null) {
      throw Exception('This garden already has a partner linked.');
    }

    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final fcmToken = await _getFcmToken();
    final code = gardenCode.toUpperCase();

    final profile = UserProfile(
      uid: uid,
      displayName: displayName,
      email: email,
      role: AppConstants.rolePartner,
      gardenCode: code,
      fcmToken: fcmToken,
    );

    final batch = _firestore.batch();

    batch.set(
      _firestore.collection(AppConstants.usersCollection).doc(uid),
      profile.toFirestore(),
    );

    batch.update(
      _firestore.collection(AppConstants.gardensCollection).doc(code),
      {'partnerUid': uid},
    );

    await batch.commit();
    await credential.user!.updateDisplayName(displayName);

    return profile;
  }

  // ── Sign In ───────────────────────────────────────────────────────────────
  Future<UserProfile> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user!.uid;
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();

    if (!doc.exists) throw Exception('User profile not found.');

    // Update FCM token on sign in
    final fcmToken = await _getFcmToken();
    if (fcmToken != null) {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(uid)
          .update({'fcmToken': fcmToken});
    }

    return UserProfile.fromFirestore(doc);
  }

  // ── Sign Out ──────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ── Forgot Password ───────────────────────────────────────────────────────
  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // ── Get User Profile ──────────────────────────────────────────────────────
  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(uid)
        .get();
    if (!doc.exists) return null;
    return UserProfile.fromFirestore(doc);
  }

  // ── Update Share Setting ──────────────────────────────────────────────────
  Future<void> updateShareSetting({
    required String uid,
    required bool shareWeather,
  }) async {
    await _firestore.collection(AppConstants.usersCollection).doc(uid).update({
      AppConstants.fieldShareWeather: shareWeather,
    });
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  String _generateGardenCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = DateTime.now().millisecondsSinceEpoch;
    final uuid = const Uuid().v4();
    // Generate a 6-char memorable code
    return List.generate(6, (i) {
      final idx = (rand + uuid.codeUnitAt(i % uuid.length)) % chars.length;
      return chars[idx];
    }).join();
  }

  Future<String?> _getFcmToken() async {
    try {
      await _messaging.requestPermission();
      return await _messaging.getToken();
    } catch (_) {
      return null;
    }
  }
}
