import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_constants.dart';
import '../models/journal_entry.dart';
import '../services/hive_service.dart';
import '../services/sentiment_service.dart';
import 'auth_provider.dart';
import 'garden_provider.dart';

// ── Sentiment Service Provider ─────────────────────────────────────────────
final sentimentServiceProvider =
    Provider<SentimentService>((ref) => SentimentService());

// ── Journal List (from Hive) ───────────────────────────────────────────────
final journalListProvider = Provider<List<JournalEntry>>((ref) {
  return ref.watch(hiveServiceProvider).getAllJournalEntries();
});

// ── Journal Notifier ───────────────────────────────────────────────────────
class JournalNotifier extends AsyncNotifier<List<JournalEntry>> {
  @override
  Future<List<JournalEntry>> build() async {
    return ref.read(hiveServiceProvider).getAllJournalEntries();
  }

  /// Saves entry LOCALLY to Hive only, then pushes mood_score to Firestore
  Future<SentimentResult> saveEntry({
    required String text,
    String? audioPath,
  }) async {
    final sentiment = ref.read(sentimentServiceProvider).analyze(text);

    final entry = JournalEntry(
      id: const Uuid().v4(),
      text: text,
      audioPath: audioPath,
      timestamp: DateTime.now(),
      moodScore: sentiment.score,
      weather: sentiment.weather,
    );

    // ✅ Save raw text LOCALLY only — never to Firestore
    await ref.read(hiveServiceProvider).saveJournalEntry(entry);

    // ✅ Push ONLY mood_score + weather to Firestore
    await ref.read(gardenNotifierProvider.notifier).updateWeatherFromJournal(
          weather: sentiment.weather,
          moodScore: sentiment.score,
        );

    // Refresh the local list
    state = AsyncData(ref.read(hiveServiceProvider).getAllJournalEntries());

    return sentiment;
  }

  Future<void> deleteEntry(String id) async {
    await ref.read(hiveServiceProvider).deleteJournalEntry(id);
    state = AsyncData(ref.read(hiveServiceProvider).getAllJournalEntries());
  }
}

final journalNotifierProvider =
    AsyncNotifierProvider<JournalNotifier, List<JournalEntry>>(
        () => JournalNotifier());
