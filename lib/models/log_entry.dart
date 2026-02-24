// ─────────────────────────────────────────────────────────────────────────────
// log_entry.dart – One row = one tray weighed.
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:convert';

/// Represents a single tray-weight log entry.
class LogEntry {
  /// Unique ID for this entry (UUID).
  final String id;

  /// When the weight was captured.
  final DateTime timestamp;

  /// Weight in kilograms (2 decimal places).
  final double weightKg;

  /// Customer name (e.g. "Sobeys", "Costco", "PC").
  final String customer;

  /// Product name (e.g. "Boneless Breasts").
  final String product;

  /// Workstation name (e.g. "Station A").
  final String station;

  /// Shift identifier (e.g. "2026-02-24_Morning").
  final String shiftId;

  /// Running total kg at the time this entry was created.
  final double runningTotalKg;

  const LogEntry({
    required this.id,
    required this.timestamp,
    required this.weightKg,
    required this.customer,
    required this.product,
    required this.station,
    required this.shiftId,
    required this.runningTotalKg,
  });

  // ── JSON Serialisation ───────────────────────────────────────────────────

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'weightKg': weightKg,
        'customer': customer,
        'product': product,
        'station': station,
        'shiftId': shiftId,
        'runningTotalKg': runningTotalKg,
      };

  factory LogEntry.fromJson(Map<String, dynamic> json) => LogEntry(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        weightKg: (json['weightKg'] as num).toDouble(),
        customer: json['customer'] as String,
        product: json['product'] as String,
        station: json['station'] as String,
        shiftId: json['shiftId'] as String,
        runningTotalKg: (json['runningTotalKg'] as num).toDouble(),
      );

  /// Convenience: encode a list of entries to a JSON string.
  static String encodeList(List<LogEntry> entries) =>
      jsonEncode(entries.map((e) => e.toJson()).toList());

  /// Convenience: decode a JSON string to a list of entries.
  static List<LogEntry> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list
        .map((e) => LogEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Create a copy with some fields changed.
  LogEntry copyWith({
    String? id,
    DateTime? timestamp,
    double? weightKg,
    String? customer,
    String? product,
    String? station,
    String? shiftId,
    double? runningTotalKg,
  }) {
    return LogEntry(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      weightKg: weightKg ?? this.weightKg,
      customer: customer ?? this.customer,
      product: product ?? this.product,
      station: station ?? this.station,
      shiftId: shiftId ?? this.shiftId,
      runningTotalKg: runningTotalKg ?? this.runningTotalKg,
    );
  }

  @override
  String toString() =>
      'LogEntry(id: $id, weight: ${weightKg.toStringAsFixed(2)} kg, '
      'customer: $customer, product: $product)';
}
