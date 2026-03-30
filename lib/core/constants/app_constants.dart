class AppConstants {
  // Hive Box Names
  static const journalBoxName = 'journalBox';
  static const settingsBoxName = 'settingsBox';

  // Firestore Collections
  static const usersCollection = 'users';
  static const gardensCollection = 'gardens';
  static const observationsCollection = 'observations';
  static const missionsCollection = 'missions';

  // Firestore Fields
  static const fieldRole = 'role';
  static const fieldGardenCode = 'gardenCode';
  static const fieldDisplayName = 'displayName';
  static const fieldShareWeather = 'shareWeatherWithPartner';
  static const fieldMotherUid = 'motherUid';
  static const fieldPartnerUid = 'partnerUid';
  static const fieldWeather = 'currentWeather';
  static const fieldMoodScore = 'moodScore';
  static const fieldLastUpdated = 'lastUpdated';
  static const fieldWateringActions = 'wateringActions';
  static const fieldFcmToken = 'fcmToken';

  // User Roles
  static const roleMother = 'mother';
  static const rolePartner = 'partner';

  // Weather States
  static const weatherSunny = 'sunny';
  static const weatherCloudy = 'cloudy';
  static const weatherRainy = 'rainy';

  // Watering Action Types
  static const actionDrankWater = 'drank_water';
  static const actionAteMeal = 'ate_meal';
  static const actionRested = 'rested';

  // Settings Keys
  static const keyShareWeather = 'shareWeatherWithPartner';
  static const keyUserRole = 'userRole';
  static const keyGardenCode = 'gardenCode';

  // Missions by Weather
  static const missionsSunny = [
    'Plan a short walk outside with her 🌸',
    'Surprise her with her favourite snack 🍪',
    'Give a 5-minute shoulder massage 💆',
    'Take a photo together and tell her she\'s beautiful 📷',
    'Make her favourite tea or coffee ☕',
  ];

  static const missionsCloudy = [
    'Handle the next nappy change 🌿',
    'Let her sleep for 2 extra hours — you\'ve got this 💪',
    'Cook or order her a warm, nutritious meal 🍲',
    'Sit with her quietly and just be present 🤍',
    'Do one household task without being asked 🏠',
  ];

  static const missionsRainy = [
    'Call her care team if she seems distressed 📞',
    'Handle all baby duties for the next 3 hours 🍼',
    'Draw her a warm bath and prepare clean clothes 🛁',
    'Tell her "You are not alone. I\'m here." 🫂',
    'Reach out to family for extra support today 👨‍👩‍👧',
  ];

  // Education Hub Content
  static const educationCards = [
    {
      'title': 'The Baby Blues',
      'body':
          'Up to 80% of new mothers experience the "baby blues" — mood swings, tearfulness, and anxiety in the first two weeks. This is hormonal and usually resolves on its own.',
      'emoji': '🌧️',
    },
    {
      'title': 'Postpartum Depression',
      'body':
          'PPD affects 1 in 5 mothers. Unlike baby blues, PPD lasts longer and goes deeper. It\'s not weakness — it\'s a medical condition that responds well to treatment.',
      'emoji': '🌿',
    },
    {
      'title': 'Your Role Matters',
      'body':
          'Partners who actively participate in newborn care reduce the mother\'s PPD risk by up to 50%. Your presence, not perfection, is what matters most.',
      'emoji': '🤍',
    },
    {
      'title': 'Sleep is Medicine',
      'body':
          'Sleep deprivation amplifies every symptom of PPD. Protecting even one 4-hour sleep block per day for the mother is one of the most powerful things you can do.',
      'emoji': '🌙',
    },
    {
      'title': 'Physical Recovery',
      'body':
          'Her body is healing from a major physical event. Staying hydrated and eating warm, nourishing meals speeds recovery and stabilises mood.',
      'emoji': '🌸',
    },
    {
      'title': 'When to Seek Help',
      'body':
          'If she expresses thoughts of self-harm, inability to care for the baby, or severe panic — contact a healthcare provider immediately. You are her lifeline.',
      'emoji': '🚨',
    },
  ];
}
