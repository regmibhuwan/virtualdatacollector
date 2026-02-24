// ─────────────────────────────────────────────────────────────────────────────
// shift_provider.dart – Central state for the current shift.
//
// Manages:
//   • Active customer & product selection
//   • Log entries list
//   • Weight stability tracking for auto-logging
//   • Camera & OCR lifecycle
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:vibration/vibration.dart';
import '../models/log_entry.dart';
import '../services/ocr_service.dart';
import '../services/settings_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class ShiftProvider extends ChangeNotifier {
  // ── Shift metadata ───────────────────────────────────────────────────────
  String _stationName = SettingsService.stationName;
  String get stationName => _stationName;
  set stationName(String v) {
    _stationName = v;
    SettingsService.setStationName(v);
    notifyListeners();
  }

  /// Auto-generated shift ID: "2026-02-24_Morning" or "2026-02-24_Afternoon".
  String get shiftId {
    final now = DateTime.now();
    final date = DateFormat('yyyy-MM-dd').format(now);
    final period = now.hour < 12 ? 'Morning' : 'Afternoon';
    return '${date}_$period';
  }

  // ── Current selections ─────────────────────────────────────────────────
  String _selectedCustomer = SettingsService.defaultCustomer;
  String get selectedCustomer => _selectedCustomer;
  set selectedCustomer(String v) {
    _selectedCustomer = v;
    notifyListeners();
  }

  String _selectedProduct = SettingsService.defaultProduct;
  String get selectedProduct => _selectedProduct;
  set selectedProduct(String v) {
    _selectedProduct = v;
    notifyListeners();
  }

  // ── Log entries ──────────────────────────────────────────────────────────
  List<LogEntry> _entries = [];
  List<LogEntry> get entries => List.unmodifiable(_entries);

  double get totalKg => _entries.fold(0.0, (sum, e) => sum + e.weightKg);
  int get totalTrays => _entries.length;

  Map<String, double> get kgPerCustomer {
    final map = <String, double>{};
    for (final e in _entries) {
      map[e.customer] = (map[e.customer] ?? 0) + e.weightKg;
    }
    return map;
  }

  Map<String, double> get kgPerProduct {
    final map = <String, double>{};
    for (final e in _entries) {
      map[e.product] = (map[e.product] ?? 0) + e.weightKg;
    }
    return map;
  }

  // ── Camera & OCR ─────────────────────────────────────────────────────────
  CameraController? _cameraController;
  CameraController? get cameraController => _cameraController;

  final OcrService _ocrService = OcrService();
  Timer? _ocrTimer;
  Timer? _logMessageTimer; // clears the "✅ Logged" toast after 3s

  bool _shiftActive = false;
  bool get shiftActive => _shiftActive;

  double? _lastDetectedWeight;
  double? get lastDetectedWeight => _lastDetectedWeight;

  bool _weightStable = false;
  bool get weightStable => _weightStable;

  int _consecutiveStableReads = 0;
  double? _lastLoggedWeight; // prevents re-logging the same weight
  double? _previousReading; // the last OCR reading (for stability comparison)

  int _ocrFailCount = 0;
  int get ocrFailCount => _ocrFailCount;

  String? _lastLogMessage;
  String? get lastLogMessage => _lastLogMessage;

  bool _cameraReady = false;
  bool get cameraReady => _cameraReady;

  // ── Initialise camera ────────────────────────────────────────────────────

  Future<void> initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        debugPrint('No cameras available');
        return;
      }

      // Prefer back camera (pointed at the scale)
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        camera,
        ResolutionPreset.medium, // good balance of speed vs quality
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.nv21,
      );

      await _cameraController!.initialize();
      _cameraReady = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  // ── Start shift ──────────────────────────────────────────────────────────

  Future<void> startShift() async {
    _shiftActive = true;
    _entries = StorageService.loadEntries(shiftId);
    _ocrFailCount = 0;
    _consecutiveStableReads = 0;
    _lastLoggedWeight = null;
    _previousReading = null;
    notifyListeners();

    _startOcrLoop();
  }

  /// Periodically capture a still frame and run OCR on it.
  /// Using takePicture() is more reliable than startImageStream() on cheap
  /// Android tablets (the image stream format can vary wildly).
  void _startOcrLoop() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    final interval = Duration(milliseconds: SettingsService.ocrIntervalMs);
    _ocrTimer = Timer.periodic(interval, (_) => _captureAndProcess());
  }

  Future<void> _captureAndProcess() async {
    if (!_shiftActive) return;
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final xFile = await _cameraController!.takePicture();
      final weight = await _ocrService.processFile(xFile.path);
      _handleWeightReading(weight);
    } catch (e) {
      debugPrint('Frame capture error: $e');
      _ocrFailCount++;
      notifyListeners();
    }
  }

  // ── Weight stability logic ───────────────────────────────────────────────

  void _handleWeightReading(double? weight) {
    if (weight == null) {
      _ocrFailCount++;
      if (_ocrFailCount > 5) notifyListeners(); // trigger warning UI
      return;
    }

    // Good read – reset fail counter
    _ocrFailCount = 0;
    _lastDetectedWeight = weight;

    final tolerance = SettingsService.weightTolerance;
    final requiredReads = SettingsService.stableReadsRequired;

    // Don't re-log if the weight hasn't changed from the last logged value
    if (_lastLoggedWeight != null &&
        (weight - _lastLoggedWeight!).abs() < tolerance) {
      _weightStable = true;
      _consecutiveStableReads = 0;
      notifyListeners();
      return;
    }

    // Stability check: is this reading close to the previous one?
    if (_previousReading != null &&
        (weight - _previousReading!).abs() <= tolerance) {
      _consecutiveStableReads++;
    } else {
      _consecutiveStableReads = 1; // new weight detected, restart counting
    }

    _previousReading = weight;
    _weightStable = _consecutiveStableReads >= requiredReads;

    // Auto-log when we first reach the required stable count
    if (_consecutiveStableReads == requiredReads) {
      _autoLog(weight);
    }

    notifyListeners();
  }

  // ── Auto-log a tray ──────────────────────────────────────────────────────

  void _autoLog(double weight) {
    _addEntry(weight);
    _lastLoggedWeight = weight;
    _consecutiveStableReads = 0;
    _showLogMessage('✅ Logged ${weight.toStringAsFixed(2)} kg');
    _triggerFeedback();
    notifyListeners();
  }

  // ── Manual log ───────────────────────────────────────────────────────────

  void manualLog() {
    if (_lastDetectedWeight == null) return;
    final w = _lastDetectedWeight!;
    _addEntry(w);
    _lastLoggedWeight = w;
    _consecutiveStableReads = 0;
    _showLogMessage('✅ Logged ${w.toStringAsFixed(2)} kg');
    _triggerFeedback();
    notifyListeners();
  }

  // ── Add entry helpers ────────────────────────────────────────────────────

  void _addEntry(double weight) {
    final runningTotal = totalKg + weight;
    final entry = LogEntry(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      weightKg: weight,
      customer: _selectedCustomer,
      product: _selectedProduct,
      station: _stationName,
      shiftId: shiftId,
      runningTotalKg: double.parse(runningTotal.toStringAsFixed(2)),
    );
    _entries.add(entry);
    _save();
  }

  /// Show the toast message for 3 seconds, then clear it.
  void _showLogMessage(String msg) {
    _lastLogMessage = msg;
    _logMessageTimer?.cancel();
    _logMessageTimer = Timer(const Duration(seconds: 3), () {
      _lastLogMessage = null;
      notifyListeners();
    });
  }

  // ── Delete an entry ──────────────────────────────────────────────────────

  void deleteEntry(String id) {
    _entries.removeWhere((e) => e.id == id);
    _recalculateRunningTotals();
    _save();
    notifyListeners();
  }

  // ── Edit an entry's customer or product ────────────────────────────────

  void editEntry(String id, {String? customer, String? product}) {
    final idx = _entries.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    _entries[idx] = _entries[idx].copyWith(
      customer: customer,
      product: product,
    );
    _save();
    notifyListeners();
  }

  void _recalculateRunningTotals() {
    double running = 0;
    for (var i = 0; i < _entries.length; i++) {
      running += _entries[i].weightKg;
      _entries[i] = _entries[i].copyWith(
        runningTotalKg: double.parse(running.toStringAsFixed(2)),
      );
    }
  }

  // ── Persist to SharedPreferences ──────────────────────────────────────

  void _save() {
    StorageService.saveEntries(shiftId, _entries);
  }

  // ── Haptic & sound feedback ──────────────────────────────────────────────

  void _triggerFeedback() {
    if (SettingsService.vibrationEnabled) {
      Vibration.vibrate(duration: 200);
    }
    if (SettingsService.soundEnabled) {
      HapticFeedback.heavyImpact();
    }
  }

  // ── End shift ────────────────────────────────────────────────────────────

  Future<void> endShift() async {
    _shiftActive = false;
    _ocrTimer?.cancel();
    _ocrTimer = null;
    _logMessageTimer?.cancel();

    _consecutiveStableReads = 0;
    _lastDetectedWeight = null;
    _lastLoggedWeight = null;
    _previousReading = null;
    _weightStable = false;
    notifyListeners();
  }

  // ── Dispose ──────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _ocrTimer?.cancel();
    _logMessageTimer?.cancel();
    _cameraController?.dispose();
    _ocrService.dispose();
    super.dispose();
  }
}
