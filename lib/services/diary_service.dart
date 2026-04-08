import 'package:hive_flutter/hive_flutter.dart';
import '../models/diary_entry.dart';

class DiaryService {
  static const String _boxName = 'diary_entries';

  Box<DiaryEntry> get _box => Hive.box<DiaryEntry>(_boxName);

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(DiaryEntryAdapter());
    await Hive.openBox<DiaryEntry>(_boxName);
  }

  List<DiaryEntry> getAllEntries() {
    final entries = _box.values.toList();
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  List<DiaryEntry> getEntriesByWeather(String weatherMain) {
    return getAllEntries()
        .where(
          (e) => e.weatherMain.toLowerCase() == weatherMain.toLowerCase(),
        )
        .toList();
  }

  Future<void> addEntry(DiaryEntry entry) async {
    await _box.add(entry);
  }

  Future<void> deleteEntry(DiaryEntry entry) async {
    await entry.delete();
  }

  bool hasEntryToday() {
    final now = DateTime.now();
    return _box.values.any(
      (e) =>
          e.date.year == now.year &&
          e.date.month == now.month &&
          e.date.day == now.day,
    );
  }

  Set<String> getAllWeatherTypes() {
    return _box.values.map((e) => e.weatherMain).toSet();
  }
}
