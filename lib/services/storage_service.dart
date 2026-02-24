// ─────────────────────────────────────────────────────────────────────────────
// storage_service.dart – Persist shift logs offline with SharedPreferences.
//
// Stores the current shift's log entries as a JSON string.
// Each shift is keyed by its shiftId so historical data isn't lost.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:shared_preferences/shared_preferences.dart';
import '../models/log_entry.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Save entries for a shift ─────────────────────────────────────────────
  static Future<void> saveEntries(
      String shiftId, List<LogEntry> entries) async {
    final json = LogEntry.encodeList(entries);
    await _prefs.setString('shift_$shiftId', json);
    // Also keep a list of known shift IDs
    final ids = getShiftIds();
    if (!ids.contains(shiftId)) {
      ids.add(shiftId);
      await _prefs.setStringList('shiftIds', ids);
    }
  }

  // ── Load entries for a shift ─────────────────────────────────────────────
  static List<LogEntry> loadEntries(String shiftId) {
    final json = _prefs.getString('shift_$shiftId');
    if (json == null || json.isEmpty) return [];
    return LogEntry.decodeList(json);
  }

  // ── List all saved shift IDs ─────────────────────────────────────────────
  static List<String> getShiftIds() {
    return _prefs.getStringList('shiftIds') ?? [];
  }

  // ── Delete a shift ───────────────────────────────────────────────────────
  static Future<void> deleteShift(String shiftId) async {
    await _prefs.remove('shift_$shiftId');
    final ids = getShiftIds();
    ids.remove(shiftId);
    await _prefs.setStringList('shiftIds', ids);
  }
}
