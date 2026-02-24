// ─────────────────────────────────────────────────────────────────────────────
// weight_parser.dart – Extracts a weight value from raw OCR text.
//
// Strategy:
//   1. Find all numbers in the OCR output (ints & decimals).
//   2. If a number is followed by "g" and > 100, treat it as grams → kg.
//   3. If a number is between 0.01 and 99.99 and has a decimal point,
//      treat it as kg directly.
//   4. Pick the *largest plausible weight* (most likely the main display).
// ─────────────────────────────────────────────────────────────────────────────

class WeightParser {
  /// Attempt to parse a weight in **kilograms** from raw OCR text.
  /// Returns `null` if no plausible weight is found.
  static double? parse(String raw) {
    if (raw.trim().isEmpty) return null;

    // Normalise: replace comma with dot, lowercase
    final text = raw.replaceAll(',', '.').toLowerCase();

    // Pattern: optional minus, digits, optional decimal, optional unit
    final regex = RegExp(r'(\d+\.?\d*)\s*(kg|g|lb)?');
    final matches = regex.allMatches(text);

    double? best;

    for (final m in matches) {
      final numStr = m.group(1);
      final unit = m.group(2);
      if (numStr == null) continue;

      double? value = double.tryParse(numStr);
      if (value == null || value <= 0) continue;

      // Convert grams to kg
      if (unit == 'g' && value > 50) {
        value = value / 1000.0;
      } else if (unit == 'g') {
        // Tiny gram value – skip, probably noise
        continue;
      } else if (unit == 'lb') {
        // Convert pounds to kg
        value = value * 0.453592;
      } else if (unit == null && value > 100) {
        // No unit but big number → probably grams
        value = value / 1000.0;
      }

      // Plausibility check: a tray weighs between 0.05 kg and 30 kg
      if (value < 0.05 || value > 30) continue;

      // Keep the largest plausible weight (main scale reading)
      if (best == null || value > best) {
        best = value;
      }
    }

    // Round to 2 decimal places
    if (best != null) {
      best = double.parse(best.toStringAsFixed(2));
    }
    return best;
  }
}
