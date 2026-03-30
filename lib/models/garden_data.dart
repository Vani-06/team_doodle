import 'package:cloud_firestore/cloud_firestore.dart';

class GardenData {
  final String gardenCode;
  final String motherUid;
  final String? partnerUid;
  final String currentWeather;
  final double moodScore;
  final DateTime lastUpdated;
  final List<Map<String, dynamic>> wateringActions;

  const GardenData({
    required this.gardenCode,
    required this.motherUid,
    this.partnerUid,
    this.currentWeather = 'sunny',
    this.moodScore = 0.5,
    required this.lastUpdated,
    this.wateringActions = const [],
  });

  factory GardenData.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GardenData(
      gardenCode: doc.id,
      motherUid: data['motherUid'] ?? '',
      partnerUid: data['partnerUid'],
      currentWeather: data['currentWeather'] ?? 'sunny',
      moodScore: (data['moodScore'] ?? 0.5).toDouble(),
      lastUpdated: (data['lastUpdated'] as Timestamp?)?.toDate() ?? DateTime.now(),
      wateringActions: List<Map<String, dynamic>>.from(
        data['wateringActions'] ?? [],
      ),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'motherUid': motherUid,
        if (partnerUid != null) 'partnerUid': partnerUid,
        'currentWeather': currentWeather,
        'moodScore': moodScore,
        'lastUpdated': FieldValue.serverTimestamp(),
        'wateringActions': wateringActions,
      };

  GardenData copyWith({
    String? partnerUid,
    String? currentWeather,
    double? moodScore,
    List<Map<String, dynamic>>? wateringActions,
  }) =>
      GardenData(
        gardenCode: gardenCode,
        motherUid: motherUid,
        partnerUid: partnerUid ?? this.partnerUid,
        currentWeather: currentWeather ?? this.currentWeather,
        moodScore: moodScore ?? this.moodScore,
        lastUpdated: lastUpdated,
        wateringActions: wateringActions ?? this.wateringActions,
      );

  String get weatherEmoji {
    switch (currentWeather) {
      case 'sunny':
        return '☀️';
      case 'cloudy':
        return '⛅';
      case 'rainy':
        return '🌧️';
      default:
        return '☀️';
    }
  }
}

class ObservationLog {
  final String id;
  final String date;
  final bool sleptFourHours;
  final bool ateMeal;
  final bool drankWater;
  final String completedBy;
  final DateTime timestamp;

  const ObservationLog({
    required this.id,
    required this.date,
    this.sleptFourHours = false,
    this.ateMeal = false,
    this.drankWater = false,
    required this.completedBy,
    required this.timestamp,
  });

  factory ObservationLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ObservationLog(
      id: doc.id,
      date: data['date'] ?? '',
      sleptFourHours: data['sleptFourHours'] ?? false,
      ateMeal: data['ateMeal'] ?? false,
      drankWater: data['drankWater'] ?? false,
      completedBy: data['completedBy'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'date': date,
        'sleptFourHours': sleptFourHours,
        'ateMeal': ateMeal,
        'drankWater': drankWater,
        'completedBy': completedBy,
        'timestamp': FieldValue.serverTimestamp(),
      };
}
