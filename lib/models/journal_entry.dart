import 'package:hive/hive.dart';

part 'journal_entry.g.dart';

@HiveType(typeId: 0)
class JournalEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final String? audioPath;

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final double moodScore;

  @HiveField(5)
  final String weather;

  JournalEntry({
    required this.id,
    required this.text,
    this.audioPath,
    required this.timestamp,
    required this.moodScore,
    required this.weather,
  });
}
