import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String displayName;
  final String email;
  final String role;
  final String gardenCode;
  final bool shareWeatherWithPartner;
  final String? fcmToken;

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.role,
    required this.gardenCode,
    this.shareWeatherWithPartner = true,
    this.fcmToken,
  });

  bool get isMother => role == 'mother';
  bool get isPartner => role == 'partner';

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      displayName: data['displayName'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'mother',
      gardenCode: data['gardenCode'] ?? '',
      shareWeatherWithPartner: data['shareWeatherWithPartner'] ?? true,
      fcmToken: data['fcmToken'],
    );
  }

  Map<String, dynamic> toFirestore() => {
        'displayName': displayName,
        'email': email,
        'role': role,
        'gardenCode': gardenCode,
        'shareWeatherWithPartner': shareWeatherWithPartner,
        if (fcmToken != null) 'fcmToken': fcmToken,
      };

  UserProfile copyWith({
    String? displayName,
    String? role,
    String? gardenCode,
    bool? shareWeatherWithPartner,
    String? fcmToken,
  }) =>
      UserProfile(
        uid: uid,
        displayName: displayName ?? this.displayName,
        email: email,
        role: role ?? this.role,
        gardenCode: gardenCode ?? this.gardenCode,
        shareWeatherWithPartner:
            shareWeatherWithPartner ?? this.shareWeatherWithPartner,
        fcmToken: fcmToken ?? this.fcmToken,
      );
}
