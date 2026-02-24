// ─────────────────────────────────────────────────────────────────────────────
// settings_service.dart – Persists user preferences via SharedPreferences.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class SettingsService {
  static late SharedPreferences _prefs;

  /// Call once at app start.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Station name ─────────────────────────────────────────────────────────
  static String get stationName =>
      _prefs.getString('stationName') ?? Defaults.stationName;
  static Future<void> setStationName(String v) =>
      _prefs.setString('stationName', v);

  // ── Default customer ─────────────────────────────────────────────────────
  static String get defaultCustomer =>
      _prefs.getString('defaultCustomer') ?? Customers.all.first;
  static Future<void> setDefaultCustomer(String v) =>
      _prefs.setString('defaultCustomer', v);

  // ── Default product ──────────────────────────────────────────────────────
  static String get defaultProduct =>
      _prefs.getString('defaultProduct') ?? Products.all.first;
  static Future<void> setDefaultProduct(String v) =>
      _prefs.setString('defaultProduct', v);

  // ── Weight tolerance (kg) ────────────────────────────────────────────────
  static double get weightTolerance =>
      _prefs.getDouble('weightTolerance') ?? Defaults.weightTolerance;
  static Future<void> setWeightTolerance(double v) =>
      _prefs.setDouble('weightTolerance', v);

  // ── Stable reads required ────────────────────────────────────────────────
  static int get stableReadsRequired =>
      _prefs.getInt('stableReads') ?? Defaults.stableReadsRequired;
  static Future<void> setStableReadsRequired(int v) =>
      _prefs.setInt('stableReads', v);

  // ── OCR interval (ms) ───────────────────────────────────────────────────
  static int get ocrIntervalMs =>
      _prefs.getInt('ocrInterval') ?? Defaults.ocrIntervalMs;
  static Future<void> setOcrIntervalMs(int v) =>
      _prefs.setInt('ocrInterval', v);

  // ── Sound enabled ────────────────────────────────────────────────────────
  static bool get soundEnabled => _prefs.getBool('soundEnabled') ?? true;
  static Future<void> setSoundEnabled(bool v) =>
      _prefs.setBool('soundEnabled', v);

  // ── Vibration enabled ────────────────────────────────────────────────────
  static bool get vibrationEnabled =>
      _prefs.getBool('vibrationEnabled') ?? true;
  static Future<void> setVibrationEnabled(bool v) =>
      _prefs.setBool('vibrationEnabled', v);
}
