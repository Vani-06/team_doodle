import 'package:dart_sentiment/dart_sentiment.dart';

import '../core/constants/app_constants.dart';

/// Runs entirely on-device. Raw text NEVER leaves the app.
class SentimentService {
  final Sentiment _sentiment = Sentiment();

  /// Returns a mood score between 0.0 (very negative) and 1.0 (very positive).
  /// Also returns the recommended weather state.
  SentimentResult analyze(String text) {
    if (text.trim().isEmpty) {
      return SentimentResult(score: 0.5, weather: AppConstants.weatherSunny);
    }

    final result = _sentiment.analysis(text, emoji: true);
    final comparative = result['comparative'] as double? ?? 0.0;

    // Map comparative score (-5 to +5 approx) → 0.0 to 1.0
    final normalized = ((comparative + 5) / 10).clamp(0.0, 1.0);

    final weather = _scoreToWeather(normalized);

    return SentimentResult(score: normalized, weather: weather);
  }

  String _scoreToWeather(double score) {
    if (score >= 0.6) return AppConstants.weatherSunny;
    if (score >= 0.35) return AppConstants.weatherCloudy;
    return AppConstants.weatherRainy;
  }

  /// Returns a human-readable mood label for the score
  static String moodLabel(double score) {
    if (score >= 0.7) return 'Blooming 🌸';
    if (score >= 0.55) return 'Growing 🌱';
    if (score >= 0.4) return 'Gentle Rain 🌧️';
    if (score >= 0.25) return 'Cloudy 🌥️';
    return 'Stormy 🌩️';
  }
}

class SentimentResult {
  final double score;
  final String weather;

  const SentimentResult({required this.score, required this.weather});
}
