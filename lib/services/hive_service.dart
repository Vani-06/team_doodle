import 'package:hive/hive.dart';

import '../core/constants/app_constants.dart';
import '../models/journal_entry.dart';

class HiveService {
  Box<JournalEntry> get _journalBox =>
      Hive.box<JournalEntry>(AppConstants.journalBoxName);

  Box get _settingsBox => Hive.box(AppConstants.settingsBoxName);

  // ── Journal Operations ─────────────────────────────────────────────────────
  Future<void> saveJournalEntry(JournalEntry entry) async {
    await _journalBox.put(entry.id, entry);
  }

  List<JournalEntry> getAllJournalEntries() {
    final entries = _journalBox.values.toList();
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  Future<void> deleteJournalEntry(String id) async {
    await _journalBox.delete(id);
  }

  List<JournalEntry> getJournalEntriesForRange(DateTime from, DateTime to) {
    return _journalBox.values
        .where((e) =>
            e.timestamp.isAfter(from) && e.timestamp.isBefore(to))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  // ── Settings Operations ────────────────────────────────────────────────────
  void saveShareSetting(bool shareWeather) {
    _settingsBox.put(AppConstants.keyShareWeather, shareWeather);
  }

  bool getShareSetting() {
    return _settingsBox.get(AppConstants.keyShareWeather, defaultValue: true);
  }

  void saveUserRole(String role) {
    _settingsBox.put(AppConstants.keyUserRole, role);
  }

  String? getUserRole() {
    return _settingsBox.get(AppConstants.keyUserRole);
  }

  void saveGardenCode(String code) {
    _settingsBox.put(AppConstants.keyGardenCode, code);
  }

  String? getGardenCode() {
    return _settingsBox.get(AppConstants.keyGardenCode);
  }

  Future<void> clearAll() async {
    await _journalBox.clear();
    await _settingsBox.clear();
  }
}
